from pathlib import Path
import re

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.text import WD_LINE_SPACING
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor

ROOT = Path(__file__).resolve().parents[1]
source = ROOT / 'docs' / 'APP_GUIDE.md'
output = ROOT / 'docs' / 'SideQuest_Product_and_Technical_Guide.docx'

doc = Document()
section = doc.sections[0]
section.top_margin = Inches(0.85)
section.bottom_margin = Inches(0.85)
section.left_margin = Inches(0.9)
section.right_margin = Inches(0.9)

styles = doc.styles
styles['Normal'].font.name = 'Aptos'
styles['Normal']._element.rPr.rFonts.set(qn('w:ascii'), 'Aptos')
styles['Normal'].font.size = Pt(10.5)
styles['Normal'].paragraph_format.space_after = Pt(7)
styles['Normal'].paragraph_format.line_spacing_rule = WD_LINE_SPACING.MULTIPLE
styles['Normal'].paragraph_format.line_spacing = 1.12
for name, size, color in [('Heading 1', 18, '1F4D3B'), ('Heading 2', 14, '1F4D3B'), ('Heading 3', 11.5, '315C4A')]:
    style = styles[name]
    style.font.name = 'Aptos Display'
    style._element.rPr.rFonts.set(qn('w:ascii'), 'Aptos Display')
    style.font.size = Pt(size)
    style.font.bold = True
    style.font.color.rgb = RGBColor.from_string(color)
    style.paragraph_format.space_before = Pt(16 if name == 'Heading 1' else 11)
    style.paragraph_format.space_after = Pt(5)

title = doc.add_paragraph()
title.paragraph_format.space_after = Pt(3)
run = title.add_run('SideQuest')
run.font.name = 'Aptos Display'
run._element.rPr.rFonts.set(qn('w:ascii'), 'Aptos Display')
run.font.size = Pt(29)
run.font.bold = True
run.font.color.rgb = RGBColor.from_string('101311')
subtitle = doc.add_paragraph('Product and Technical Guide  |  Learn system design one question at a time.')
subtitle.runs[0].font.color.rgb = RGBColor.from_string('4E6459')
subtitle.paragraph_format.space_after = Pt(16)

in_code = False
for raw in source.read_text().splitlines():
    line = raw.strip()
    if line.startswith('```'):
        in_code = not in_code
        continue
    if not line:
        continue
    line = re.sub(r'\*\*(.*?)\*\*', r'\1', line)
    line = re.sub(r'`([^`]+)`', r'\1', line)
    if line.startswith('# '):
        continue
    if line.startswith('### '):
        doc.add_heading(line[4:], level=3)
    elif line.startswith('## '):
        doc.add_heading(line[3:], level=1)
    elif line.startswith('- '):
        p = doc.add_paragraph(style='List Bullet')
        p.add_run(line[2:])
    elif line[:2].isdigit() and '. ' in line[:4]:
        p = doc.add_paragraph(style='List Number')
        p.add_run(line.split('. ', 1)[1])
    elif in_code:
        p = doc.add_paragraph()
        p.paragraph_format.left_indent = Inches(.22)
        p.paragraph_format.space_after = Pt(1)
        r = p.add_run(line)
        r.font.name = 'Courier New'
        r.font.size = Pt(8.5)
        r.font.color.rgb = RGBColor.from_string('315C4A')
    else:
        doc.add_paragraph(line)

footer = section.footer.paragraphs[0]
footer.alignment = 2
footer.add_run('SideQuest · Product and Technical Guide')
footer.runs[0].font.size = Pt(8)
footer.runs[0].font.color.rgb = RGBColor.from_string('6B756E')
doc.save(output)
print(output)
