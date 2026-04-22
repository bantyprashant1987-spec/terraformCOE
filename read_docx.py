from docx import Document

doc = Document('Enterprise_Terraform_Strategy_Review (1).docx')

print("=" * 80)
print("Enterprise Terraform Strategy Review Document")
print("=" * 80)

for para in doc.paragraphs:
    if para.text.strip():
        print(para.text)

print("\n" + "=" * 80)
print("TABLES:")
print("=" * 80)

for table in doc.tables:
    for row in table.rows:
        row_data = [cell.text for cell in row.cells]
        print(" | ".join(row_data))
    print()
