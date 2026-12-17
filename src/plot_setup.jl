#=
`@plot_setup` macro: sets up PyPlot/seaborn plotting in the caller's global scope.

The macro only *builds* code; everything is evaluated in the calling module (normally
`Main`), so PyPlot is never loaded inside a package module (which caused segfaults).
PConv itself therefore does not depend on PyPlot — the calling project must provide
PyPlot, PyCall and LaTeXStrings.

Usage (top level of a script only, not inside functions):

    using PConv
    @plot_setup          # :std style
    @plot_setup :paper

Do NOT additionally `import PyPlot as plt` in the script — the macro does `using PyPlot`.
Style files live in `<PConv>/styles/<key>.mplstyle`.
=#

"""
    @plot_setup [style = :std]

Load PyPlot, PyCall, LaTeXStrings and seaborn (`sns`) into the caller's global scope,
define `CM`, `make_iterable`, `set_style` and gridspec range indexing, and apply the
style `<PConv>/styles/<style>.mplstyle`. Must be called at top level.
"""
macro plot_setup(style = QuoteNode(:std))
    styledir = pkgdir(@__MODULE__, "styles")
    code = quote
        using PyPlot
        using PyCall
        using LaTeXStrings
        sns = pyimport("seaborn")

        const CM = 1 / 2.54

        make_iterable(ax) = ax isa PyObject ? [ax] : ax
        _pyslice(i, j) = pycall(pybuiltin("slice"), PyObject, i, j)

        function Base.getindex(A::PyObject, r::UnitRange{<:Integer}, j::Integer)
            isempty(r) && error("Empty UnitRange!")
            return get(A, (_pyslice(r[1] - 1, r[end]), j - 1))
        end

        function Base.getindex(A::PyObject, i::Integer, r::UnitRange{<:Integer})
            isempty(r) && error("Empty UnitRange!")
            return get(A, (i - 1, _pyslice(r[1] - 1, r[end])))
        end

        function Base.getindex(A::PyObject, r1::UnitRange{<:Integer}, r2::UnitRange{<:Integer})
            isempty(r1) && error("Empty UnitRange!")
            isempty(r2) && error("Empty UnitRange!")
            return get(A, (_pyslice(r1[1] - 1, r1[end]), _pyslice(r2[1] - 1, r2[end])))
        end

        function set_style(key::Symbol = :std)
            plt.matplotlib.style.use(joinpath($styledir, "$key.mplstyle"))
            plt.matplotlib.use("TkAgg")
        end

        set_style($style)
    end
    # :toplevel evaluates statement by statement (like lines in a file), which avoids
    # world-age errors from using PyPlot/PyCall right after loading them.
    return esc(Expr(:toplevel, code.args...))
end
