#!/usr/bin/env python3
"""
TransformarBioAI - Unified Pipeline Entry Point
================================================

Runs the complete biomass analysis pipeline or individual stages.

Usage:
    python3 run_pipeline.py generate --model Perplexity --max-species 3
    python3 run_pipeline.py split output/analyses/ output/split/
    python3 run_pipeline.py convert --input output/split/ --output output/converted/
    python3 run_pipeline.py upload --directory output/converted/
    python3 run_pipeline.py all --model Perplexity --max-species 3
"""

import sys
import argparse


def cmd_generate(args):
    """Stage 1: Generate LLM analyses from Excel database."""
    from pipeline.biomass_generator import BiomassGenerator

    generator = BiomassGenerator(
        excel_file=args.excel,
        model_name=args.model,
        output_dir=args.output,
        batch_size=args.batch_size,
        max_species=args.max_species,
    )
    generator.run_generation()


def cmd_split(args):
    """Stage 2: Split analyses by individual products."""
    from pipeline.split_biomass_by_product import main as split_main

    sys.argv = ['split_biomass_by_product.py', args.input_dir, args.output_dir]
    split_main()


def cmd_convert(args):
    """Stage 3: Convert AI format to Transformar.bio format."""
    from pipeline.format_converter import FormatConverter

    converter = FormatConverter()
    converter.convert_folder_ai_to_bio(args.input, args.output)


def cmd_upload(args):
    """Stage 4: Upload to PostgreSQL database."""
    from pipeline.orchestrate_json_upload import TransformationOrchestrator

    orchestrator = TransformationOrchestrator(json_directory=args.directory)
    orchestrator.run_full_orchestration()


def cmd_all(args):
    """Run all 4 stages sequentially."""
    print("=" * 60)
    print("TransformarBioAI - Complete Pipeline")
    print("=" * 60)

    analyses_dir = args.output
    split_dir = "output/split"
    converted_dir = "output/converted"

    # Stage 1
    print("\n--- Stage 1: Generate LLM Analyses ---")
    from pipeline.biomass_generator import BiomassGenerator
    generator = BiomassGenerator(
        excel_file=args.excel,
        model_name=args.model,
        output_dir=analyses_dir,
        max_species=args.max_species,
    )
    generator.run_generation()

    # Stage 2
    print("\n--- Stage 2: Split by Products ---")
    from pipeline.split_biomass_by_product import main as split_main
    sys.argv = ['split_biomass_by_product.py', analyses_dir, split_dir]
    split_main()

    # Stage 3
    print("\n--- Stage 3: Convert to Transformar.bio Format ---")
    from pipeline.format_converter import FormatConverter
    converter = FormatConverter()
    converter.convert_folder_ai_to_bio(split_dir, converted_dir)

    # Stage 4
    print("\n--- Stage 4: Upload to Database ---")
    from pipeline.orchestrate_json_upload import TransformationOrchestrator
    orchestrator = TransformationOrchestrator(json_directory=converted_dir)
    orchestrator.run_full_orchestration()

    print("\n" + "=" * 60)
    print("Pipeline complete!")
    print("=" * 60)


def main():
    parser = argparse.ArgumentParser(
        description='TransformarBioAI - Biomass Revalorization Pipeline',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  python3 run_pipeline.py generate --model Perplexity --max-species 3
  python3 run_pipeline.py split output/analyses/ output/split/
  python3 run_pipeline.py convert --input output/split/ --output output/converted/
  python3 run_pipeline.py upload --directory output/converted/
  python3 run_pipeline.py all --model Perplexity --max-species 3
        """,
    )
    subparsers = parser.add_subparsers(dest='stage', help='Pipeline stage to run')

    # Stage 1: Generate
    gen = subparsers.add_parser('generate', help='Generate LLM analyses from Excel database')
    gen.add_argument('--model', default='Perplexity', help='LLM model (default: Perplexity)')
    gen.add_argument('--max-species', type=int, default=None, help='Max species to process')
    gen.add_argument('--batch-size', type=int, default=5, help='Batch size (default: 5)')
    gen.add_argument('--excel', default='data/input/biomass_db.xlsx', help='Excel database path')
    gen.add_argument('--output', default='output/analyses', help='Output directory')

    # Stage 2: Split
    sp = subparsers.add_parser('split', help='Split analyses by individual products')
    sp.add_argument('input_dir', nargs='?', default='output/analyses', help='Input directory')
    sp.add_argument('output_dir', nargs='?', default='output/split', help='Output directory')

    # Stage 3: Convert
    conv = subparsers.add_parser('convert', help='Convert to Transformar.bio format')
    conv.add_argument('--input', default='output/split', help='Input directory')
    conv.add_argument('--output', default='output/converted', help='Output directory')

    # Stage 4: Upload
    up = subparsers.add_parser('upload', help='Upload to PostgreSQL database')
    up.add_argument('--directory', default='output/converted', help='JSON files directory')
    up.add_argument('--dry-run', action='store_true', help='Validate without uploading')

    # All stages
    all_cmd = subparsers.add_parser('all', help='Run complete pipeline (all 4 stages)')
    all_cmd.add_argument('--model', default='Perplexity', help='LLM model (default: Perplexity)')
    all_cmd.add_argument('--max-species', type=int, default=None, help='Max species to process')
    all_cmd.add_argument('--excel', default='data/input/biomass_db.xlsx', help='Excel database path')
    all_cmd.add_argument('--output', default='output/analyses', help='Output directory')

    args = parser.parse_args()

    if not args.stage:
        parser.print_help()
        sys.exit(1)

    commands = {
        'generate': cmd_generate,
        'split': cmd_split,
        'convert': cmd_convert,
        'upload': cmd_upload,
        'all': cmd_all,
    }
    commands[args.stage](args)


if __name__ == '__main__':
    main()
