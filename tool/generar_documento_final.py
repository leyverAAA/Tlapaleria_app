"""Genera el documento final en DOCX a partir del Markdown del proyecto.

Uso:
    python tool/generar_documento_final.py

Salida:
    docs/DOCUMENTO_FINAL_TLAPALERIA.docx

El PDF se genera después con Word (ver README o ejecutar el comando de PowerShell
documentado al final de este archivo).
"""

from __future__ import annotations

import re
from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK, WD_LINE_SPACING
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor

ROOT = Path(__file__).resolve().parents[1]
MD_PATH = ROOT / "docs" / "DOCUMENTO_FINAL_TLAPALERIA.md"
OUT_PATH = ROOT / "docs" / "DOCUMENTO_FINAL_TLAPALERIA.docx"

ORANGE = "F97316"
ORANGE_DEEP = "EA580C"
ORANGE_TINT = "FFF3E8"
ORANGE_TINT_STRONG = "FDE7D6"
CHARCOAL = "1C1917"
MUTED = "6B6560"
BORDER = "E7E5E4"
SUCCESS = "15803D"
DANGER = "DC2626"
WHITE = "FFFFFF"
CODE_BG = "F2EFEA"

GALLERY = [
    ("01_splash.png", "Splash", "Logo, nombre y carga inicial"),
    ("02_login.png", "Inicio de sesión", "Correo y contraseña"),
    ("03_inicio_pos.png", "Inicio / POS", "Venta en curso e historial del día"),
    ("04_catalogo.png", "Catálogo", "Búsqueda, filtros y stock"),
    ("05_detalle.png", "Detalle", "Producto, precio y acción de venta"),
    ("06_venta_actual.png", "Venta actual", "Cantidades, subtotal y total"),
    ("07_confirmar_cobro.png", "Confirmación de cobro", "Total y número de artículos"),
    ("08_admin_producto.png", "Formulario de producto", "CRUD e imagen por asset/URL"),
    ("09_perfil.png", "Perfil", "Cuenta, rol y cierre de sesión"),
]


def rgb(hex_color: str) -> RGBColor:
    return RGBColor.from_string(hex_color)


def set_cell_shading(cell, fill: str) -> None:
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), fill)
    tc_pr.append(shd)


def set_cell_border(cell, **kwargs) -> None:
    tc = cell._tc
    tc_pr = tc.get_or_add_tcPr()
    tc_borders = tc_pr.first_child_found_in("w:tcBorders")
    if tc_borders is None:
        tc_borders = OxmlElement("w:tcBorders")
        tc_pr.append(tc_borders)
    for edge in ("top", "left", "bottom", "right", "insideH", "insideV"):
        if edge in kwargs:
            data = kwargs[edge]
            tag = "w:{}".format(edge)
            element = tc_borders.find(qn(tag))
            if element is None:
                element = OxmlElement(tag)
                tc_borders.append(element)
            for key in ["sz", "val", "color", "space"]:
                if key in data:
                    element.set(qn("w:{}".format(key)), str(data[key]))


def set_table_borders(table, color: str = BORDER, size: int = 4) -> None:
    tbl = table._tbl
    tbl_pr = tbl.tblPr
    tbl_borders = tbl_pr.first_child_found_in("w:tblBorders")
    if tbl_borders is None:
        tbl_borders = OxmlElement("w:tblBorders")
        tbl_pr.append(tbl_borders)
    for edge in ("top", "left", "bottom", "right", "insideH", "insideV"):
        tag = "w:{}".format(edge)
        element = tbl_borders.find(qn(tag))
        if element is None:
            element = OxmlElement(tag)
            tbl_borders.append(element)
        element.set(qn("w:val"), "single")
        element.set(qn("w:sz"), str(size))
        element.set(qn("w:space"), "0")
        element.set(qn("w:color"), color)


def set_repeat_table_header(row) -> None:
    tr = row._tr
    tr_pr = tr.get_or_add_trPr()
    tbl_header = OxmlElement("w:tblHeader")
    tbl_header.set(qn("w:val"), "true")
    tr_pr.append(tbl_header)


def prevent_row_split(row) -> None:
    tr = row._tr
    tr_pr = tr.get_or_add_trPr()
    cant_split = OxmlElement("w:cantSplit")
    tr_pr.append(cant_split)


def set_cell_margins(cell, top=60, bottom=60, left=80, right=80) -> None:
    tc = cell._tc
    tc_pr = tc.get_or_add_tcPr()
    tc_mar = tc_pr.first_child_found_in("w:tcMar")
    if tc_mar is None:
        tc_mar = OxmlElement("w:tcMar")
        tc_pr.append(tc_mar)
    for key, value in (("top", top), ("left", left), ("bottom", bottom), ("right", right)):
        node = tc_mar.find(qn("w:{}".format(key)))
        if node is None:
            node = OxmlElement("w:{}".format(key))
            tc_mar.append(node)
        node.set(qn("w:w"), str(value))
        node.set(qn("w:type"), "dxa")


def add_field(paragraph, instruction: str, placeholder: str = "1") -> None:
    run = paragraph.add_run()
    begin = OxmlElement("w:fldChar")
    begin.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText")
    instr.set(qn("xml:space"), "preserve")
    instr.text = instruction
    separate = OxmlElement("w:fldChar")
    separate.set(qn("w:fldCharType"), "separate")
    text = OxmlElement("w:t")
    text.text = placeholder
    end = OxmlElement("w:fldChar")
    end.set(qn("w:fldCharType"), "end")
    run._r.append(begin)
    run._r.append(instr)
    run._r.append(separate)
    run._r.append(text)
    run._r.append(end)


INLINE_RE = re.compile(r"(\*\*.+?\*\*|`.+?`)")


def add_runs(paragraph, text: str, size: float | None = None, color: str | None = None,
             bold: bool = False, italic: bool = False) -> None:
    """Agrega texto con soporte básico para **negritas** y `código`."""
    parts = INLINE_RE.split(text)
    for part in parts:
        if not part:
            continue
        is_bold = bold
        is_code = False
        content = part
        if part.startswith("**") and part.endswith("**") and len(part) > 4:
            content = part[2:-2]
            is_bold = True
        elif part.startswith("`") and part.endswith("`") and len(part) > 2:
            content = part[1:-1]
            is_code = True
        run = paragraph.add_run(content)
        run.bold = is_bold
        run.italic = italic
        if is_code:
            run.font.name = "Consolas"
            run._element.rPr.rFonts.set(qn("w:eastAsia"), "Consolas")
            run.font.size = Pt((size or 10.5) - 0.8)
        elif size is not None:
            run.font.size = Pt(size)
        if color:
            run.font.color.rgb = rgb(color)


def style_document(doc: Document) -> None:
    section = doc.sections[0]
    section.page_width = Inches(8.5)
    section.page_height = Inches(11)
    section.top_margin = Inches(0.75)
    section.bottom_margin = Inches(0.7)
    section.left_margin = Inches(0.85)
    section.right_margin = Inches(0.85)
    section.header_distance = Inches(0.35)
    section.footer_distance = Inches(0.3)

    normal = doc.styles["Normal"]
    normal.font.name = "Calibri"
    normal._element.rPr.rFonts.set(qn("w:eastAsia"), "Calibri")
    normal.font.size = Pt(10.5)
    normal.font.color.rgb = rgb(CHARCOAL)
    normal.paragraph_format.space_after = Pt(5)
    normal.paragraph_format.line_spacing = 1.12

    h1 = doc.styles["Heading 1"]
    h1.font.name = "Calibri"
    h1._element.rPr.rFonts.set(qn("w:eastAsia"), "Calibri")
    h1.font.size = Pt(19)
    h1.font.bold = True
    h1.font.color.rgb = rgb(ORANGE_DEEP)
    h1.paragraph_format.space_before = Pt(4)
    h1.paragraph_format.space_after = Pt(8)
    h1.paragraph_format.keep_with_next = True

    h2 = doc.styles["Heading 2"]
    h2.font.name = "Calibri"
    h2._element.rPr.rFonts.set(qn("w:eastAsia"), "Calibri")
    h2.font.size = Pt(13)
    h2.font.bold = True
    h2.font.color.rgb = rgb(CHARCOAL)
    h2.paragraph_format.space_before = Pt(13)
    h2.paragraph_format.space_after = Pt(4)
    h2.paragraph_format.keep_with_next = True

    h3 = doc.styles["Heading 3"]
    h3.font.name = "Calibri"
    h3._element.rPr.rFonts.set(qn("w:eastAsia"), "Calibri")
    h3.font.size = Pt(11)
    h3.font.bold = True
    h3.font.color.rgb = rgb(ORANGE_DEEP)
    h3.paragraph_format.space_before = Pt(8)
    h3.paragraph_format.space_after = Pt(3)
    h3.paragraph_format.keep_with_next = True

    for style_name in ("List Bullet", "List Number"):
        style = doc.styles[style_name]
        style.font.name = "Calibri"
        style.font.size = Pt(10.5)
        style.paragraph_format.space_after = Pt(2)
        style.paragraph_format.line_spacing = 1.08


def add_header_footer(doc: Document) -> None:
    section = doc.sections[0]
    section.different_first_page_header_footer = True

    header = section.header
    p = header.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    add_runs(p, "Tlapalería App  ·  Documento final del proyecto", size=8, color=MUTED)
    p.paragraph_format.space_after = Pt(0)
    # Línea inferior del encabezado.
    p_pr = p._p.get_or_add_pPr()
    p_bdr = OxmlElement("w:pBdr")
    bottom = OxmlElement("w:bottom")
    bottom.set(qn("w:val"), "single")
    bottom.set(qn("w:sz"), "6")
    bottom.set(qn("w:space"), "4")
    bottom.set(qn("w:color"), BORDER)
    p_bdr.append(bottom)
    p_pr.append(p_bdr)

    footer = section.footer
    fp = footer.paragraphs[0]
    fp.paragraph_format.space_before = Pt(0)
    fp.paragraph_format.space_after = Pt(0)
    fp.alignment = WD_ALIGN_PARAGRAPH.LEFT
    # Tabulador derecho para el número de página.
    pf = fp.paragraph_format
    pf.tab_stops.add_tab_stop(Inches(6.8), alignment=2)  # 2 = RIGHT
    add_runs(fp, "Proyecto Final Flutter  ·  Grupo 5", size=8, color=MUTED)
    fp.add_run("\t")
    add_runs(fp, "Página ", size=8, color=MUTED)
    add_field(fp, "PAGE")
    add_runs(fp, " de ", size=8, color=MUTED)
    add_field(fp, "NUMPAGES")


def add_cover(doc: Document) -> None:
    # Banda superior.
    band = doc.add_table(rows=1, cols=1)
    band.alignment = WD_TABLE_ALIGNMENT.CENTER
    band.autofit = False
    band.columns[0].width = Inches(6.8)
    cell = band.cell(0, 0)
    cell.width = Inches(6.8)
    set_cell_shading(cell, ORANGE)
    set_cell_border(cell, top={"val": "nil"}, left={"val": "nil"}, right={"val": "nil"}, bottom={"val": "nil"})
    row = band.rows[0]
    row.height = Inches(0.34)
    p = cell.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(5)
    p.paragraph_format.space_after = Pt(3)
    add_runs(p, "PROYECTO FINAL  ·  DESARROLLO DE APLICACIONES MÓVILES CON FLUTTER", size=8.5, color=WHITE, bold=True)

    doc.add_paragraph().paragraph_format.space_after = Pt(0)
    logo = ROOT / "assets" / "images" / "Logo.png"
    if logo.exists():
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.space_before = Pt(18)
        p.paragraph_format.space_after = Pt(8)
        p.add_run().add_picture(str(logo), width=Inches(1.25))

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(8)
    p.paragraph_format.space_after = Pt(0)
    add_runs(p, "TLAPALERÍA APP", size=34, color=CHARCOAL, bold=True)

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(2)
    p.paragraph_format.space_after = Pt(0)
    add_runs(p, "Punto de venta móvil para tlapalería", size=15, color=ORANGE_DEEP, bold=True)

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(4)
    p.paragraph_format.space_after = Pt(18)
    add_runs(p, "Documento final del proyecto  ·  Versión 2.0.0+2", size=10.5, color=MUTED)

    # Línea naranja.
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(16)
    p_pr = p._p.get_or_add_pPr()
    p_bdr = OxmlElement("w:pBdr")
    bottom = OxmlElement("w:bottom")
    bottom.set(qn("w:val"), "single")
    bottom.set(qn("w:sz"), "18")
    bottom.set(qn("w:space"), "1")
    bottom.set(qn("w:color"), ORANGE)
    p_bdr.append(bottom)
    p_pr.append(p_bdr)

    info = [
        ("Materia", "Desarrollo de Aplicaciones Móviles con Flutter"),
        ("Docente", "Mtro. Mario Alberto Gea Pérez"),
        ("Integrantes", "Leyver Aaron Gonzalez Mendoza\nZaid Emanuel Hernandez Espinosa\nBenjamin Alberto Arce Hernandez"),
        ("Grupo", "5"),
        ("Ruta del proyecto", "Ruta A — Cliente real (tlapalería/ferretería)"),
        ("Fecha de entrega", "10 de diciembre de 2026"),
        ("Repositorio", "github.com/leyverAAA/Tlapaleria_app"),
    ]
    table = doc.add_table(rows=len(info), cols=2)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    table.columns[0].width = Inches(1.55)
    table.columns[1].width = Inches(4.65)
    for i, (label, value) in enumerate(info):
        left, right = table.rows[i].cells
        left.width = Inches(1.55)
        right.width = Inches(4.65)
        for c in (left, right):
            set_cell_margins(c, top=55, bottom=55, left=90, right=90)
            set_cell_border(
                c,
                top={"val": "nil"},
                left={"val": "nil"},
                right={"val": "nil"},
                bottom={"val": "single", "sz": 4, "color": BORDER},
            )
        set_cell_shading(left, ORANGE_TINT)
        p = left.paragraphs[0]
        p.paragraph_format.space_after = Pt(0)
        add_runs(p, label, size=9, color=ORANGE_DEEP, bold=True)
        p = right.paragraphs[0]
        p.paragraph_format.space_after = Pt(0)
        for j, line in enumerate(value.split("\n")):
            if j:
                p.add_run().add_break()
            add_runs(p, line, size=9.5, color=CHARCOAL)

    doc.add_paragraph().paragraph_format.space_after = Pt(0)

    # Nota de transparencia en portada.
    note = doc.add_table(rows=1, cols=1)
    note.alignment = WD_TABLE_ALIGNMENT.CENTER
    note.autofit = False
    note.columns[0].width = Inches(6.2)
    cell = note.cell(0, 0)
    cell.width = Inches(6.2)
    set_cell_shading(cell, ORANGE_TINT)
    set_cell_border(
        cell,
        left={"val": "single", "sz": 24, "color": ORANGE},
        top={"val": "nil"},
        right={"val": "nil"},
        bottom={"val": "nil"},
    )
    set_cell_margins(cell, top=110, bottom=110, left=150, right=140)
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    add_runs(p, "Documento elaborado a partir del código, la configuración y las verificaciones reales del repositorio. "
                "Las capturas de interfaz se generaron desde la app actual con un usuario de demostración. "
                "Los datos del cliente y la evidencia de Ruta A que no existen en el repositorio se marcan como pendientes; "
                "no se inventaron.", size=8.8, color=CHARCOAL)

    doc.add_page_break()


def add_toc(doc: Document) -> None:
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(12)
    add_runs(p, "Contenido", size=21, color=ORANGE_DEEP, bold=True)

    sections = [
        ("Resumen ejecutivo", "Estado general y nota de transparencia"),
        ("1. Identificación del proyecto", "Ficha, integrantes y roles"),
        ("2. Descripción del proyecto", "Problema, objetivos, usuarios y alcance"),
        ("3. Funcionalidades terminadas", "Flujo principal, tabla de funciones y multimedia"),
        ("4. Tecnologías utilizadas", "Stack, Firebase y alineación con la base"),
        ("5. Datos y arquitectura", "Código, modelos, colecciones y reglas"),
        ("6. Instalación y uso", "Requisitos, Firebase, operación y APK"),
        ("7. Evidencias y evaluación", "Pruebas, capturas, Ruta A, demo y pendientes"),
        ("Anexos", "Reproducibilidad, archivos clave y uso de IA"),
    ]
    for idx, (title, subtitle) in enumerate(sections):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(2)
        p.paragraph_format.space_after = Pt(0)
        p.paragraph_format.left_indent = Inches(0.15)
        p.paragraph_format.first_line_indent = Inches(-0.15)
        add_runs(p, f"{idx + 1:02d}  ", size=9, color=ORANGE_DEEP, bold=True)
        add_runs(p, title, size=10.5, color=CHARCOAL, bold=True)
        add_runs(p, "   ·   " + subtitle, size=9, color=MUTED)

    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(18)
    add_runs(p, "Documento con los siete apartados solicitados en la rúbrica final, "
                "capturas de la interfaz actual y una declaración explícita de los pendientes.",
             size=9, color=MUTED, italic=True)
    doc.add_page_break()


def add_callout(doc: Document, lines: list[str]) -> None:
    if not lines:
        return
    table = doc.add_table(rows=1, cols=1)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    table.columns[0].width = Inches(6.7)
    cell = table.cell(0, 0)
    cell.width = Inches(6.7)
    set_cell_shading(cell, ORANGE_TINT)
    set_cell_border(
        cell,
        left={"val": "single", "sz": 24, "color": ORANGE},
        top={"val": "nil"},
        right={"val": "nil"},
        bottom={"val": "nil"},
    )
    set_cell_margins(cell, top=95, bottom=95, left=140, right=130)
    first = True
    for line in lines:
        text = re.sub(r"^>\s?", "", line).strip()
        if not text:
            continue
        p = cell.paragraphs[0] if first else cell.add_paragraph()
        first = False
        p.paragraph_format.space_after = Pt(1)
        p.paragraph_format.line_spacing = 1.08
        add_runs(p, text, size=9.2, color=CHARCOAL)
    # Espacio después del callout.
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(0)
    p.paragraph_format.line_spacing = 0.5


def add_code_block(doc: Document, lines: list[str]) -> None:
    table = doc.add_table(rows=1, cols=1)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    table.columns[0].width = Inches(6.7)
    cell = table.cell(0, 0)
    cell.width = Inches(6.7)
    set_cell_shading(cell, CODE_BG)
    set_cell_border(
        cell,
        left={"val": "single", "sz": 12, "color": BORDER},
        top={"val": "single", "sz": 4, "color": BORDER},
        right={"val": "single", "sz": 4, "color": BORDER},
        bottom={"val": "single", "sz": 4, "color": BORDER},
    )
    set_cell_margins(cell, top=75, bottom=75, left=110, right=100)
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    p.paragraph_format.line_spacing = 1.0
    for i, line in enumerate(lines):
        if i:
            p.add_run().add_break()
        run = p.add_run(line.replace("\t", "    "))
        run.font.name = "Consolas"
        run._element.rPr.rFonts.set(qn("w:eastAsia"), "Consolas")
        run.font.size = Pt(8.4)
        run.font.color.rgb = rgb(CHARCOAL)
    spacer = doc.add_paragraph()
    spacer.paragraph_format.space_after = Pt(0)
    spacer.paragraph_format.line_spacing = 0.6


def add_table(doc: Document, rows: list[list[str]]) -> None:
    if not rows:
        return
    cols = max(len(r) for r in rows)
    normalized = [r + [""] * (cols - len(r)) for r in rows]
    table = doc.add_table(rows=len(normalized), cols=cols)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = True
    set_table_borders(table)
    # Anchos aproximados según contenido, con mínimo y máximo.
    max_lens = [max(len(row[c]) for row in normalized) for c in range(cols)]
    min_width = 0.55
    raw = [max(min_width, min(2.4, 0.16 * (n + 3))) for n in max_lens]
    total = sum(raw)
    available = 6.7
    widths = [max(0.55, available * w / total) for w in raw]
    scale = available / sum(widths)
    widths = [w * scale for w in widths]

    for r_idx, row in enumerate(normalized):
        is_header = r_idx == 0
        table_row = table.rows[r_idx]
        prevent_row_split(table_row)
        if is_header:
            set_repeat_table_header(table_row)
        for c_idx, value in enumerate(row):
            cell = table_row.cells[c_idx]
            cell.width = Inches(widths[c_idx])
            set_cell_margins(cell, top=55, bottom=55, left=75, right=75)
            if is_header:
                set_cell_shading(cell, ORANGE_TINT_STRONG)
            elif r_idx % 2 == 0:
                set_cell_shading(cell, "FBFAF9")
            p = cell.paragraphs[0]
            p.paragraph_format.space_after = Pt(0)
            p.paragraph_format.line_spacing = 1.0
            add_runs(p, value, size=8.7, color=CHARCOAL, bold=is_header)
    spacer = doc.add_paragraph()
    spacer.paragraph_format.space_after = Pt(0)
    spacer.paragraph_format.line_spacing = 0.6


def add_gallery(doc: Document) -> None:
    doc.add_page_break()
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(8)
    add_runs(p, "Capturas de la interfaz actual", size=15, color=ORANGE_DEEP, bold=True)
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(10)
    add_runs(p, "Generadas desde los widgets reales de la app con un usuario de demostración "
                "(393 × 852 dp). No sustituyen la validación del APK en un dispositivo Android.",
             size=8.8, color=MUTED, italic=True)

    groups = [GALLERY[:6], GALLERY[6:]]
    for group_idx, group in enumerate(groups):
        if group_idx:
            doc.add_page_break()
        cols = 3
        table = doc.add_table(rows=(len(group) + cols - 1) // cols, cols=cols)
        table.alignment = WD_TABLE_ALIGNMENT.CENTER
        table.autofit = False
        for c in range(cols):
            table.columns[c].width = Inches(2.05)
        for idx, (filename, title, description) in enumerate(group):
            row = idx // cols
            col = idx % cols
            cell = table.cell(row, col)
            cell.width = Inches(2.05)
            set_cell_border(cell, top={"val": "nil"}, left={"val": "nil"},
                            right={"val": "nil"}, bottom={"val": "nil"})
            set_cell_margins(cell, top=40, bottom=40, left=45, right=45)
            p = cell.paragraphs[0]
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            p.paragraph_format.space_after = Pt(2)
            image_path = ROOT / "docs" / "capturas" / "final" / filename
            if image_path.exists():
                p.add_run().add_picture(str(image_path), width=Inches(1.66))
            p = cell.add_paragraph()
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            p.paragraph_format.space_after = Pt(0)
            add_runs(p, title, size=8.2, color=CHARCOAL, bold=True)
            p = cell.add_paragraph()
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            p.paragraph_format.space_after = Pt(0)
            add_runs(p, description, size=7.2, color=MUTED)
        for idx in range(len(group), (len(group) + cols - 1) // cols * cols):
            row = idx // cols
            col = idx % cols
            cell = table.cell(row, col)
            set_cell_border(cell, top={"val": "nil"}, left={"val": "nil"},
                            right={"val": "nil"}, bottom={"val": "nil"})
    spacer = doc.add_paragraph()
    spacer.paragraph_format.space_after = Pt(4)
    spacer.paragraph_format.line_spacing = 0.6


def parse_markdown(doc: Document, md: str) -> None:
    lines = md.splitlines()
    # Ignorar la portada del Markdown; el DOCX tiene portada propia.
    if "<!-- INICIO_CONTENIDO -->" in lines:
        lines = lines[lines.index("<!-- INICIO_CONTENIDO -->") + 1 :]

    i = 0
    first_h1 = True
    while i < len(lines):
        line = lines[i]
        stripped = line.strip()

        if not stripped:
            i += 1
            continue

        if stripped == "---":
            i += 1
            continue

        if stripped == "[GALERIA]":
            add_gallery(doc)
            i += 1
            continue

        if stripped.startswith("```"):
            code_lines = []
            i += 1
            while i < len(lines) and not lines[i].strip().startswith("```"):
                code_lines.append(lines[i].rstrip())
                i += 1
            add_code_block(doc, code_lines)
            i += 1
            continue

        if stripped.startswith("# "):
            # No se espera un H1 dentro del contenido; se trata como H2 de sección.
            p = doc.add_paragraph(style="Heading 2")
            add_runs(p, stripped[2:].strip())
            i += 1
            continue

        if stripped.startswith("## "):
            text = stripped[3:].strip()
            p = doc.add_paragraph(style="Heading 1")
            if not first_h1:
                p.paragraph_format.page_break_before = True
            first_h1 = False
            add_runs(p, text)
            i += 1
            continue

        if stripped.startswith("### "):
            p = doc.add_paragraph(style="Heading 2")
            add_runs(p, stripped[4:].strip())
            i += 1
            continue

        if stripped.startswith("#### "):
            p = doc.add_paragraph(style="Heading 3")
            add_runs(p, stripped[5:].strip())
            i += 1
            continue

        # Tabla Markdown.
        if stripped.startswith("|") and i + 1 < len(lines) and re.match(r"^\s*\|?[\s:|-]+\|?\s*$", lines[i + 1]):
            table_lines = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                table_lines.append(lines[i].strip())
                i += 1
            rows = []
            for idx, row_line in enumerate(table_lines):
                if idx == 1 and re.match(r"^\|?[\s:|-]+\|?$", row_line):
                    continue
                inner = row_line.strip()
                if inner.startswith("|"):
                    inner = inner[1:]
                if inner.endswith("|"):
                    inner = inner[:-1]
                cells = [c.strip() for c in inner.split("|")]
                rows.append(cells)
            add_table(doc, rows)
            continue

        # Cita / callout.
        if stripped.startswith(">"):
            quote_lines = []
            while i < len(lines) and lines[i].strip().startswith(">"):
                quote_lines.append(lines[i].rstrip())
                i += 1
            add_callout(doc, quote_lines)
            continue

        # Listas.
        if re.match(r"^[-*]\s+", stripped):
            p = doc.add_paragraph(style="List Bullet")
            text = re.sub(r"^[-*]\s+", "", stripped)
            add_runs(p, text)
            i += 1
            continue

        if re.match(r"^\d+\.\s+", stripped):
            p = doc.add_paragraph()
            p.paragraph_format.left_indent = Inches(0.3)
            p.paragraph_format.first_line_indent = Inches(-0.22)
            p.paragraph_format.space_after = Pt(2)
            add_runs(p, stripped)
            i += 1
            continue

        # Párrafo normal.
        p = doc.add_paragraph()
        add_runs(p, stripped)
        i += 1


def build() -> None:
    md = MD_PATH.read_text(encoding="utf-8")
    doc = Document()
    style_document(doc)
    add_header_footer(doc)
    add_cover(doc)
    add_toc(doc)
    parse_markdown(doc, md)

    # Propiedades del documento.
    doc.core_properties.title = "Tlapalería App — Documento final del proyecto"
    doc.core_properties.subject = "Proyecto Final Flutter · Etapa 2"
    doc.core_properties.author = "Leyver Aaron Gonzalez Mendoza; Zaid Emanuel Hernandez Espinosa; Benjamin Alberto Arce Hernandez"
    doc.core_properties.keywords = "Flutter, Firebase, POS, tlapalería, Provider, Firestore"
    doc.core_properties.comments = "Generado desde docs/DOCUMENTO_FINAL_TLAPALERIA.md"

    doc.save(OUT_PATH)
    print(f"DOCX generado: {OUT_PATH}")
    print("Para generar el PDF con Word:")
    print("  powershell -ExecutionPolicy Bypass -File tool/exportar_documento_final.ps1")


if __name__ == "__main__":
    build()
