// CV of Bernat Font — Typst version of b-fg/CV.tex
//
// Build:  make            (fetches Google Scholar metrics, then typst compile)
//         typst compile main.typ build/main.pdf
//
// The reference lists are generated from main.bib: every entry of a given
// BibTeX type is listed automatically (newest first), see template/bib.typ.

#import "template/cv.typ": *

// All bib entries as data: (type, key, fields) dictionaries.
#let refs = load-bib(read("main.bib"))

// Google Scholar metrics written by get_scholar_data.py (CI refreshes weekly).
#let scholar = json(".scholar_cache/scholar_data.json")
#let scholar-url = "https://scholar.google.com/citations?hl=en&user=FSwTh_gAAAAJ"

#show: cv.with(
  name: "Dr. Bernat Font",
  email: "b.font@tudelft.nl",
  website: "https://b-fg.github.io",
)

#section[Research interests][
  computational fluid dynamics; machine learning; turbulence modelling; numerical methods; high-performance computing.
]

#section[Experience][
  #entry(date: [2024--])[
    *Assistant Professor*, Ship Hydromechanics section, Technische Universiteit Delft, Netherlands. \
    _Focus_: Data-Informed CFD, i.e. data exploitation to improve current CFD methods:
    - Acceleration of scale-resolving simulations using generative methods
    - Data-driven wall models for non-equilibrium turbulent boundary layers
    - Active flow control using reinforcement learning
    - Discovery of governing equations from raw data
  ]

  #entry(date: [2021--2023])[
    *Postdoctoral Researcher*, Large-scale Computational Fluid Dynamics group, Barcelona Supercomputing Center, Spain. \
    _Topics_:
    - NextSim EU project -- Next generation of industrial aerodynamic simulation code
    - Machine learning for CFD: wall models and active flow control
    - Turbulence modelling for high-order scale-resolving simulations
  ]

  #entry(date: [2020--2021])[
    *Researcher*, Mathematical Institute, Oxford University, UK. \
    _Topic_: Transport of porous particles in fluid flow.
  ]

  #entry(date: [2017--2020])[
    *Visiting PhD Researcher*, Institute of High-Performance Computing, A\*STAR, Singapore.
  ]
]

#section[Education][
  #entry(date: [2015--2021])[
    *Ph.D.* Computational Fluid Dynamics, University of Southampton, UK. \
    _Thesis_: Modelling of Flow Past Long Cylindrical Structures. (#link("https://b-fg.github.io/assets/pdf/Font_2020_PhD_Modelling_of_Flow_Past_Long_Cylindrical_Structures.pdf", mono[eprint])) \
    _Supervisors_: Prof. G.D. Weymouth, Prof. O.R. Tutty, Dr. V.-T. Nguyen. \
    _Visiting Researcher_: Research attachment funded by the ARAP mobility scheme, Institute of High-Performance Computing, A\*STAR, Singapore.
  ]

  #entry(date: [2014--2015])[
    *M.Sc.* Computational Fluid Dynamics, Cranfield University, UK. \
    _Thesis_: High-order Shock-capturing Schemes for Micro Shock Tubes. (#link("https://b-fg.github.io/assets/pdf/Font_2015_MSc_High-order_Shock-capturing_Schemes_for_Micro_Shock_Tubes.pdf", mono[eprint])) \
    _Supervisor_: Dr. L. Könözsy. \
    _Double Degree with Enginyeria Superior in Aeronautical Engineering_.
  ]

  #entry(date: [2012--2015])[
    *Enginyeria Superior* Aeronautical Engineering, Universitat Politècnica de Catalunya, Spain. \
    _Mentor_: Prof. C.-D. Pérez-Segarra. \
    _Equivalent to Master of Engineering_.
  ]

  #entry(date: [2009--2012])[
    *Enginyeria Tècnica* Aeronautical Engineering, Universitat Politècnica de Catalunya, Spain. \
    _Equivalent to Bachelor of Engineering_.
  ]
]

#pagebreak()

#section(right: [
  #link(scholar-url, mono[Google scholar]): Citations $= #scholar.citations$, h-index $= #scholar.h_index$, i10-index $= #scholar.i10_index$
])[Publications][
  #subsection[Peer-reviewed journal articles]
  #bib-list(refs, type: "article")

  #subsection[Peer-reviewed symposium proceedings]
  #bib-list(refs, type: "inproceedings")

  #subsection[Conference proceedings]
  #bib-list(refs, type: "proceedings")

  // #subsection[Conference abstracts]
  // #bib-list(refs, type: "conference")
]

#section[Invited Talks][
  #bib-list(refs, type: "bill")
]

#section[Grants][
  #bib-list(refs, type: "grant")
]

#section[Reviewer][
  #rev-enum(
    link("https://arc.aiaa.org/journal/AIAAJ")[AIAA Journal],
    link("https://www.sciencedirect.com/journal/journal-of-computational-physics")[Journal of Computational Physics],
    link("https://www.cambridge.org/core/journals/journal-of-fluid-mechanics")[Journal of Fluid Mechanics],
    link("https://www.nature.com/ncomms/")[Nature Communications],
    link("https://link.springer.com/journal/10494")[Flow, Turbulence & Combustion],
    link("https://www.sciencedirect.com/journal/journal-of-wind-engineering-and-industrial-aerodynamics")[Journal of Wind Engineering & Industrial Aerodynamics],
    link("https://link.springer.com/journal/11071")[Nonlinear Dynamics],
    link("https://www.sciencedirect.com/journal/ocean-engineering")[Ocean Engineering],
    link("https://www.cambridge.org/core/journals/data-centric-engineering")[Data-Centric Engineering],
    link("https://www.sciencedirect.com/journal/results-in-engineering")[Results in Engineering],
    link("https://link.springer.com/journal/366")[Engineering with Computers],
  )
]

#section[Committee & Editorial Services][
  #rev-enum(
    link("https://ml4fluids2026.github.io/")[ML4Fluids 2026 Conference orginizing committee],
    [Guest Editor for Machine Learning for Fluid Dynamics 2026 Special Issue of Flow, Turbulence and Combustion],
    link("https://www.ercoftac.org/about/ercoftac-da-vinci-competition/")[ERCOFTAC da Vinci PhD award 2026 selection committee],
  )
]

#section[Student supervision][
  Mentored and supervised students at different stages of their educational program such as Undergraduate students, MSc students, and PhD students.
  As a mentor, the goal is to motivate students to pursue an interesting scientific topic while providing guidance throughout the process of learning and achieving.

  #subsection[PhD students]
  #dated-rows(
    ([E. Chillón, Machine-learning methods for accelerating scale-resolving simulations of turbulent flows, TU Delft], [2026--]),
    ([P. Muñoz, Non-equilibrium wall modelling using machine learning, Barcelona Supercomputing Center], [2024--]),
    ([M. Cabral, Physics-based machine learning of marine hydrodynamics, TU Delft], [2023--]),
  )

  #subsection[MSc projects]
  #dated-rows(
    ([Gaussian bump Bayesian optimization for turbulence transition control, TU Delft], [2026]),
    ([Matthias Claeys, Accelerating Incompressible CFD with Latent-Space Neural ODEs, TU Delft (#link("https://repository.tudelft.nl/record/uuid:39dd3adc-9c14-460d-9253-14b45d6679cb", mono[url]))], [2026]),
    ([E. van der Weide, Numerical model of Sarsia tubulosa jellyfish, TU Delft (#link("https://repository.tudelft.nl/record/uuid:341ea62d-250a-49dc-a6af-fe81bd77a627", mono[url]))], [2026]),
    ([E. Chillón, Acceleration of an AMG pressure solver using graph neural networks, TU Delft (#link("https://repository.tudelft.nl/record/uuid:48c769a9-c336-482f-ba06-61e5088725b5", mono[url]))], [2025]),
    ([B.U. Ekizoğlu, Predicting wake-induced interactions of tandem Flettner rotors, TU Delft (#link("https://repository.tudelft.nl/record/uuid:924cb7b7-483d-42a8-a977-9a6996fa3f72", mono[url]))], [2025]),
    ([K. von Streit, Flow field prediction using physics based machine learning, University of Southampton], [2020]),
    ([I. Elizalde Castells, Machine-learning wall model for bluff bodies forces calculation, University of Southampton], [2019]),
  )

  #subsection[Undergraduate projects]
  #dated-rows(
    ([I. Simó Muñoz, Discovering new scaling laws in turbulent boundary layers via multi-expression programming, Universitat Politècnica de Catalunya (#link("http://hdl.handle.net/2117/372288", mono[url]))], [2021]),
    ([M. Tosquella Riera, Discovering new expressions for the vortex trajectories and velocity profiles of synthetic jets, Universitat Politècnica de Catalunya (#link("http://hdl.handle.net/2117/365135", mono[url]))], [2021]),
  )
]

#section[Teaching][
  Lecturer at TU Delft. Also, served as demonstrator and marker of multiple modules during my PhD.
  Demonstration-related tasks involved preparing and delivering the laboratory sessions which included a theory part and an experimental part.
  Additionally, served as lecturer of the BSC summer school on AI and HPC delivering a lecture on AI for CFD.

  #entry(date: [2024--])[
    Lecturer at TU Delft
    - Instructor at Computational Fluid Dynamics for Engineers (ME45155): Machine learning for CFD
    - Instructor at Hydromechanics (MT2461): Hydrofoil lab, exam preparation, marking
    - Invited lecturer at Numerical Ship Hydrodynamics (MT44025): Turbulence modelling
  ]

  #entry(date: [2022])[
    Lecturer at the PUMPS+AI Summer School, Barcelona Supercomputing Center
    - Machine learning for computational fluid dynamics (#link("https://pumps.bsc.es/2022/", mono[url]))
  ]

  #entry(date: [2015--2017])[
    Demonstrator, University of Southampton
    - Aerodynamics: Nozzle lab
    - Propulsion: Ramjet, turbojet and rocket engine labs
    - Aerothermodynamics: Marking of lab reports
  ]
]

#section[Software][
  *Programming languages & libraries*: Fortran, Julia, MPI, Python with PyTorch, Keras, and Tensorflow.

  *Selection of popular repositories*:
  #bib-list(refs, numbering: none, keys: (
    "Font2024SmartSOD2D",
    "Weymouth2023WaterLily",
    "Font2020SANSpy",
    "Font2019f2py",
    "Font2018nuatsbot",
    "Font2016PostProc",
  ))
]

#section[Open science statement][
  I advocate for open science.
  Most of my papers have an e-print version that can be downloaded for free either on #link("https://arxiv.org/search/physics?searchtype=author&query=Font%2C+B")[arXiv] or #link("https://b-fg.github.io/publications")[my website.]
  The software I develop is also open-source, and you can find it in my #link("https://github.com/b-fg")[GitHub repository].
]
