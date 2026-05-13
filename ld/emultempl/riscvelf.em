# This shell script emits a C file. -*- C -*-
#   Copyright (C) 2004-2024 Free Software Foundation, Inc.
#
# This file is part of the GNU Binutils.
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, write to the Free Software
# Foundation, Inc., 51 Franklin Street - Fifth Floor, Boston,
# MA 02110-1301, USA.

fragment <<EOF

#include "ldmain.h"
#include "ldctor.h"
#include "elf/riscv.h"
#include "elfxx-riscv.h"

static struct riscv_elf_params params = { .relax_gp = 1,
					  .check_uleb128 = 0, .auto_zcmt = 1,};
EOF

# Define some shell vars to insert bits of code into the standard elf
# parse_args and list_options functions.  */
PARSE_AND_LIST_LONGOPTS=${PARSE_AND_LIST_LONGOPTS}'
    { "relax-gp", no_argument, NULL, OPTION_RELAX_GP },
    { "no-relax-gp", no_argument, NULL, OPTION_NO_RELAX_GP },
    { "check-uleb128", no_argument, NULL, OPTION_CHECK_ULEB128 },
    { "no-check-uleb128", no_argument, NULL, OPTION_NO_CHECK_ULEB128 },
    { "auto-zcmt", no_argument, NULL, OPTION_AUTO_ZCMT },
    { "no-auto-zcmt", no_argument, NULL, OPTION_NO_AUTO_ZCMT },
'

PARSE_AND_LIST_OPTIONS=${PARSE_AND_LIST_OPTIONS}'
  fprintf (file, _("  --relax-gp                  Perform GP relaxation\n"));
  fprintf (file, _("  --no-relax-gp               Don'\''t perform GP relaxation\n"));
  fprintf (file, _("  --check-uleb128             Check if SUB_ULEB128 has non-zero addend\n"));
  fprintf (file, _("  --no-check-uleb128          Don'\''t check if SUB_ULEB128 has non-zero addend\n"));
  fprintf (file, _("  --auto-zcmt                 Automated ZCMT instruction configuration\n"));
  fprintf (file, _("  --no-auto-zcmt              Don'\''t automated ZCMT instruction configuration\n"));
'

PARSE_AND_LIST_ARGS_CASES=${PARSE_AND_LIST_ARGS_CASES}'
    case OPTION_RELAX_GP:
      params.relax_gp = 1;
      break;

    case OPTION_NO_RELAX_GP:
      params.relax_gp = 0;
      break;

    case OPTION_CHECK_ULEB128:
      params.check_uleb128 = 1;
      break;

    case OPTION_NO_CHECK_ULEB128:
      params.check_uleb128 = 0;
      break;
    
    case OPTION_AUTO_ZCMT:
      params.auto_zcmt = 1;
      break;

    case OPTION_NO_AUTO_ZCMT:
      params.auto_zcmt = 0;
      break;
'

fragment <<EOF
static void
riscv_elf_before_allocation (void)
{
  gld${EMULATION_NAME}_before_allocation ();

  if (link_info.discard == discard_sec_merge)
    link_info.discard = discard_l;

  if (!bfd_link_relocatable (&link_info))
    {
      /* We always need at least some relaxation to handle code alignment.  */
      if (RELAXATION_DISABLED_BY_USER)
	TARGET_ENABLE_RELAXATION;
      else
	ENABLE_RELAXATION;
    }

  link_info.relax_pass = 5;
}

static void
gld${EMULATION_NAME}_after_allocation (void)
{
  int need_layout = 0;

  /* Don't attempt to discard unused .eh_frame sections until the final link,
     as we can't reliably tell if they're used until after relaxation.  */
  if (!bfd_link_relocatable (&link_info))
    {
      need_layout = bfd_elf_discard_info (link_info.output_bfd, &link_info);
      if (need_layout < 0)
	{
	  einfo (_("%X%P: .eh_frame/.stab edit: %E\n"));
	  return;
	}
    }

  /* PR 27566, if the phase of data segment is exp_seg_relro_adjust,
     that means we are still adjusting the relro, and shouldn't do the
     relaxations at this stage.  Otherwise, we will get the symbol
     values beofore handling the relro, and may cause truncated fails
     when the relax range crossing the data segment.  One of the solution
     is to monitor the data segment phase while relaxing, to know whether
     the relro has been handled or not.

     I think we probably need to record more information about data
     segment or alignments in the future, to make sure it is safe
     to doing relaxations.  */
  enum phase_enum *phase = &(expld.dataseg.phase);
  bfd_elf${ELFSIZE}_riscv_set_data_segment_info (&link_info, (int *) phase);

  ldelf_map_segments (need_layout);
}

/* This is a convenient point to tell BFD about target specific flags.
   After the output has been created, but before inputs are read.  */

static void
riscv_create_output_section_statements (void)
{
  /* See PR 22920 for an example of why this is necessary.  */
  if (strstr (bfd_get_target (link_info.output_bfd), "riscv") == NULL)
    {
      /* The RISC-V backend needs special fields in the output hash structure.
	 These will only be created if the output format is a RISC-V format,
	 hence we do not support linking and changing output formats at the
	 same time.  Use a link followed by objcopy to change output formats.  */
      einfo (_("%F%P: error: cannot change output format"
	       " whilst linking %s binaries\n"), "RISC-V");
      return;
    }

  riscv_elf${ELFSIZE}_set_options (&link_info, &params);
}

static bool
riscv_use_table_jump (struct bfd_link_info *info)
{
  unsigned xlen = ${ELFSIZE};
  riscv_subset_list_t subsets;
  bool ret;

  /* If relax is disabled by user, table jump insn
    will not be generated.  */
  if (info->disable_target_specific_optimizations >= 1)
    return false;

  if (!bfd_link_executable (info))
    return false;

  bfd *obfd = info->output_bfd;
  obj_attribute *out_attr = elf_known_obj_attributes_proc (obfd);

  memset(&subsets, 0, sizeof(riscv_subset_list_t));

  riscv_parse_subset_t riscv_rps_ld_out =
	{&subsets, _bfd_error_handler, &xlen, NULL, false, NULL, false};

  if (!riscv_parse_subset (&riscv_rps_ld_out, out_attr[Tag_RISCV_arch].s))
    return false;

  ret = riscv_subset_supports (&riscv_rps_ld_out, "zcmt");

  riscv_release_subset_list (&subsets);

  return ret;
}

#define TABLE_SEC_FLGS ( \
	SEC_CODE | SEC_ALLOC | SEC_LOAD \
	| SEC_HAS_CONTENTS | SEC_READONLY \
	| SEC_IN_MEMORY | SEC_KEEP \
	| SEC_RELOC \
	| SEC_LINKER_CREATED /* to skip output of LTO pass.  */ \
	)

static bfd*
riscv_get_last_bfd (struct bfd_link_info *info)
{
  bfd *abfd = info->input_bfds;
  if (!abfd)
    return NULL;
  while (abfd->link.next)
    abfd = abfd->link.next;
  return abfd;
}

static asection *
riscv_elf_create_target_section (struct bfd_link_info *info, bfd *abfd,
				 char *sec_name, char *sym_name,
				 bfd_size_type sec_size,
				 unsigned int sec_aligned_power,
				 flagword flags)
{
  asection *itable;
  struct bfd_link_hash_entry *h;

  /* Create section.  */
  itable = bfd_make_section_with_flags (abfd, sec_name, flags);

  if (itable && riscv_use_table_jump(info))
    {
      itable->size = sec_size;
      itable->alignment_power = sec_aligned_power;
      itable->contents = bfd_zalloc (abfd, itable->size);
      itable->gc_mark = 1;

      /* Add a symbol in the head of target section to objdump clearly.  */
      h = bfd_link_hash_lookup (info->hash, sym_name,
				false, false, false);
      _bfd_generic_link_add_one_symbol
	(info, info->output_bfd, sym_name,
	 BSF_GLOBAL | BSF_WEAK, itable, 0, (const char *) NULL, false,
	 get_elf_backend_data (info->output_bfd)->collect, &h);
    }
  return itable;
}


static void
riscv_elf_after_check_relocs (void)
{
    struct riscv_elf_link_hash_table *htab = riscv_elf_hash_table (&link_info);
    bfd *abfd;
    flagword flags;

    riscv_table_jump_htab_t *tjhtab = htab->table_jump_htab;
      abfd = riscv_get_last_bfd (&link_info);
      if (abfd)
	{
	  flags = TABLE_SEC_FLGS;
	  tjhtab->tablejump_sec_owner = abfd;
	  /* Since we'll adjust the table size in "riscv_elf_execit_build_itable",
	     it is okay to set the size to the maximum here.  */
	  tjhtab->tablejump_sec = riscv_elf_create_target_section (&link_info,
	    abfd, TABLE_JUMP_SEC_NAME, "_JVT_BASE_", 4*512, 6, flags);
	}
    after_check_relocs_default ();
}
EOF

LDEMUL_BEFORE_ALLOCATION=riscv_elf_before_allocation
LDEMUL_AFTER_ALLOCATION=gld${EMULATION_NAME}_after_allocation
LDEMUL_CREATE_OUTPUT_SECTION_STATEMENTS=riscv_create_output_section_statements
LDEMUL_AFTER_CHECK_RELOCS=riscv_elf_after_check_relocs