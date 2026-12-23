#let make_author_metadata(authors) = {
	if type(authors) == str {
		return authors
	}
	return authors.flatten().join(" ")
}

#let report(title: none, subtitle: none, authors: none, date: datetime.today()) = {
	set document(title: title, author: make_author_metadata(authors))
	set text(size: 16pt)
	set page(numbering: none)

	set align(center + horizon)
	block()[
    #text(1.25em)[*ĐẠI HỌC QUỐC GIA TP. HỒ CHÍ MINH*]
    
    #text(1.25em)[*TRƯỜNG ĐẠI HỌC KHOA HỌC TỰ NHIÊN*]
    
    #text(1.25em)[Khoa Công nghệ thông tin]
    
		#image("hcmus_logo.png", height: 12em)
		#text(2em)[*#title*]

		#text(1.5em, subtitle)

		#if type(authors) == str [
			#text(authors)
		] else [
			#table(
				columns: 2,
				inset: 10pt,
				align: left,
				table.header([*MSSV*], [*Họ và Tên*]),
				..authors.flatten(),
			)
		]
	]

	set align(bottom)
	date.display()

	pagebreak()
	counter(page).update(1)
}
