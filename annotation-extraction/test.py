from pdfminer.high_level import extract_text

# text = extract_text("/Users/max/work/projects/annotation-extraction/acl25-arg-classification-frame.pdf")
# print(text)


import fitz  # PyMuPDF

def extract_highlights(pdf_path):
    doc = fitz.open(pdf_path)
    highlights = []

    for page_num, page in enumerate(doc):
        for annot in page.annots():
            if annot.type[0] == 8:  # Highlight
                quadpoints = annot.vertices
                text = ""
                for i in range(0, len(quadpoints), 4):
                    rect = fitz.Quad(quadpoints[i:i+4]).rect
                    words = page.get_text("words")  # List of words on the page
                    for w in words:
                        word_rect = fitz.Rect(w[:4])
                        if rect.intersects(word_rect):
                            text += w[4] + " "
                highlights.append((page_num + 1, text.strip()))
    return highlights

# Example usage
pdf_path = "/Users/max/work/projects/annotation-extraction/acl25-arg-classification-frame.pdf"
highlights = extract_highlights(pdf_path)
for page, text in highlights:
    print(f"Page {page}: {text}")
print(len(highlights))