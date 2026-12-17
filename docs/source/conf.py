# Configuration file for the Sphinx documentation builder.
#
# For the full list of built-in configuration values, see the documentation:
# https://www.sphinx-doc.org/en/master/usage/configuration.html
#
# Project information
# https://www.sphinx-doc.org/en/master/usage/configuration.html#project-information
#
# General configuration
# https://www.sphinx-doc.org/en/master/usage/configuration.html#general-configuration
#
# Options for HTML output
# https://www.sphinx-doc.org/en/master/usage/configuration.html#options-for-html-output
#
# Options for Pydantic models
# https://autodoc-pydantic.readthedocs.io/en/stable/users/configuration.html

import os
import sys
import subprocess
import importlib
import pkgutil
from pathlib import Path

# This file is docs/source/conf.py, so the project root is two levels up.
# Resolve it from __file__ rather than the working directory, which differs
# between a local `sphinx-build` and a Read the Docs build.
_PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
sys.path.insert(0, _PROJECT_ROOT)


def _preimport_laura() -> None:
    """Import every ``laura`` submodule before Sphinx starts.

    ``sphinx-autodoc-typehints`` resolves ``if TYPE_CHECKING:`` blocks by
    re-importing modules with ``typing.TYPE_CHECKING`` forced True. Any
    pydantic model class built while that flag is set fails to construct
    (``PydanticSchemaGenerationError`` on ``__pydantic_extra__``), which
    previously left ``laura.translator.converters.base`` and the ASTRA /
    Ocelot / OPAL code writers undocumented. Importing them here -- before
    that machinery is active -- puts them in ``sys.modules``, and autodoc
    reuses the cached module instead of re-importing it.

    Failures are ignored: modules needing an absent optional dependency
    (Ocelot, Xsuite, openpyxl, ...) fall back to ``autodoc_mock_imports``.
    """
    try:
        import laura
    except Exception:
        return
    for info in pkgutil.walk_packages(laura.__path__, prefix="laura."):
        try:
            importlib.import_module(info.name)
        except Exception:
            pass


_preimport_laura()

# The schema reference pages are generated, not committed.
from laura.schema.postprocess_docs import generate as _generate_schema_docs  # noqa: E402

_generate_schema_docs(Path(__file__).parent / "schema")

# pip does not install examples/, so each docs version offers its own as a zip (committed files only)
subprocess.run(
    ["git", "archive", "--format=zip", "--prefix=laura-examples/",
     "-o", str(Path(__file__).parent / "laura-examples.zip"), "HEAD", "examples"],
    cwd=_PROJECT_ROOT, check=True,
)


def get_git_revision_hash(short: bool = True) -> str:
    """Returns the hash representing the current git revision

    :param bool short: Return the short version of the hash
    :returns: Hash representing the current local commit
    """
    command = "git rev-parse --short HEAD" if short else "git rev-parse HEAD"
    revision = subprocess.check_output(command.split())
    return revision.decode("ascii").strip()


def get_git_revision_tags() -> str:
    """Returns tags associated with the current git revision

    :returns: Tags assigned the the current local commit
    """
    command = "git tag --points-at HEAD"
    tags = subprocess.check_output(command.split())
    if len(tags) != 0:
        return tags.decode("ascii").strip()
    else:
        return None


def skip_member(app, what, name, obj, skip, options):
    if name == "Field":  # or any attribute you find problematic
        return True
    return skip


# Prevent sphinx-autodoc-typehints from trying to process pydantic.Field
def suppress_pydantic_field_signature(
    app, what, name, obj, options, signature, return_annotation
):
    # Returning (signature, return_annotation) unchanged disables modification
    return (None, None)


def setup(app):
    # Keep your skip_member hook
    app.connect("autodoc-skip-member", skip_member)
    # Add this to stop autodoc-typehints signature unwrapping
    app.connect("autodoc-process-signature", suppress_pydantic_field_signature)


# # use custom theme to set html width
# def setup(app):
#     app.add_css_file("my_theme.css")


# set project name, author and copyright
author = "James Jones, Alex Brynes, Matthew King, Mark Johnson"
copyright = "2025, STFC ASTeC"
project = "LAURA"

# fetch version (commit hash or release tags) from git
_git_tags = get_git_revision_tags()
version = get_git_revision_hash(short=True) if _git_tags is None else _git_tags

# set sphinx extensions
extensions = [
    "sphinx.ext.autodoc",
    "sphinx.ext.napoleon",
    "sphinx.ext.viewcode",
    "sphinxcontrib.bibtex",
    "sphinx_autodoc_typehints",
    # "sphinxcontrib.autodoc_pydantic",
    "sphinx.ext.mathjax",  # enables math rendering
    "myst_parser",         # enables Markdown source files
    "sphinxcontrib.mermaid",  # enables Mermaid diagrams in Markdown files
    # "myst_nb",
]


# set sphinx options
source_suffix = {
    ".rst": "restructuredtext",
    ".md": "myst",
}
master_doc = "index"  # name for the root document
exclude_patterns = ["_build"]  # patterns to exclude when looking for source files
templates_path = ["_templates"]  # list of paths that contain extra templates
add_function_parentheses = True  # display function and method names with parentheses
add_module_names = False  # don't include module names before object names
pygments_style = "sphinx"  # style for highlighting of source code
bibtex_bibfiles = ["references.bib"]

# MyST-Parser options
myst_heading_anchors = 3  # auto-generate heading anchors for h1/h2/h3
myst_fence_as_directive = {"mermaid"}  # treat ```mermaid fences as sphinxcontrib.mermaid directives

# set automodapi options
automodapi_toctreedirnm = (
    "autodoc"  # relative path to automodapi generated documentation
)
automodapi_writereprocessed = False  # special flag for automodapi debugging
typehints_fully_qualified = False  # don't include module names before object names
always_document_param_types = True
typehints_document_rtype = True  # adds :rtype: directives for autodoc type hints

automodsumm_inherited_members = (
    False  # don't include inherited members in documentations for classes
)

# set options for pydantic models
autodoc_pydantic_model_show_json = (
    False  # don't include JSON schema for pydantic models
)
autodoc_pydantic_model_show_field_summary = (
    True  # don't include a bullet-point list of model fields
)
autodoc_pydantic_model_show_config_summary = (
    False  # don't include model configurations for pydantic models
)
autodoc_pydantic_field_list_validators = (
    True  # don't list validators for pydantic model fields
)
autodoc_pydantic_field_show_constraints = (
    False  # don't list constraints for pydantic model fields
)
autodoc_pydantic_model_show_validator_summary = (
    False  # dont' include validator methods for pydantic models
)
autodoc_pydantic_model_show_validator_members = (
    False  # don't include documentation for validator methods
)
autodoc_pydantic_field_doc_policy = "both"  # shows docstrings and Field descriptions
# autodoc_typehints = "none"

autodoc_mock_imports = [
    "ocelot",           # optional accelerator-code dependency
    "xsuite",           # optional accelerator-code dependency
    "xtrack",           # optional accelerator-code dependency (used by xsuite converters)
    "cheetah",          # optional accelerator-code dependency
    "wake_t",           # optional accelerator-code dependency
]

numfig = True


autodoc_default_options = {
    "exclude-members": ",".join(
        [
            "model_post_init",
            "model_fields",
            "model_config",
            "model_computed_fields",
            "model_dump",
            "model_dump_json",
            "model_validate",
            "model_validate_json",
            "model_copy",
            "model_json_schema",
            "construct",
            "schema",
            "schema_json",
            "dict",
            "json",
        ]
    ),
    "members": True,
    "undoc-members": True,
    "inherited-members": False,
}


autodoc_pydantic_settings_show_config_summary = False

autodoc_pydantic_field_list_validators = False
autodoc_pydantic_model_show_validator_members = False

suppress_warnings = [
    # Ambiguous python cross-references: bare `set` / `type` in docstrings match
    # several autodoc'd members (gpt_setfile.set, SDDSObject.type, ...).
    "ref.python",
    "myst.xref_missing",    # .md files link to .yaml files which Sphinx cannot resolve as cross-references
    "ref.any",              # suppress any-role cross-reference parse failures
    "ref.c",                # .yaml paths in markdown links are misidentified as C cross-references
    "ref.cpp",              # .yaml paths in markdown links are misidentified as C++ cross-references
]

# NOTE: the build also emits ~100 "duplicate object description of
# laura.models.element.<Class>.hardware_type/hardware_model" warnings. These are
# cosmetic -- the rendered HTML contains exactly one anchor per name -- and are
# NOT covered by the "ref.python" entry above: sphinx.domains.python logs them
# without a `type=`, so suppress_warnings has no handle on them at all.

# nb_execution_mode = "off"  # options: "off", "auto", "force"


# mapping to other projects' documentation pages
intersphinx_mapping = {
    "numpy": ("https://docs.scipy.org/doc/numpy/", None),
    "pandas": ("https://pandas.pydata.org/pandas-docs/stable/", None),
    "python": ("https://docs.python.org/3", None),
}

# set HTML output options
html_theme = "sphinx_rtd_theme"  # set HTML themse (read the docs theme)
# html_logo = "icon.png"  # set logo for top-left corner of HTML pages (file not present)
# html_favicon = "favicon.ico"  # set HTML favicon (file not present)
html_static_path = ["_static"]
html_css_files = ["custom.css"]  # sticky first column and header for wide tables

# set mathjax equation rendering options
mathjax3_config = {"chtml": {"displayAlign": "left", "displayIndent": "2em"}}

# set date and time format string
today_fmt = "%A %B %d %Y (%H:%M:%S)"
