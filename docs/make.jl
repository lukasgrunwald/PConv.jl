using Documenter, PConv

makedocs(sitename="PConv.jl",
        modules = [PConv],
        warnonly = [:missing_docs], # Undocumented docstrings only warn instead of failing the build
        pages = [
            "Home" => "index.md",
            "Library" => "docs.md"]
        )

deploydocs(repo = "github.com/lukasgrunwald/PConv.jl.git")
