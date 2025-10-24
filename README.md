# Green Building Consulting

Blockchain solution designed to streamline green building certification processes. Consultants guide projects through LEED, BREEAM, or other sustainability standards while tracking material selections, performance metrics, and certification milestones on-chain.

Consultants register on the platform and work with building owners to create certification projects. Material selections are recorded with sustainability scores, and performance is verified across energy, water, and materials categories. When total scores exceed 240 points (80% across three categories), projects automatically achieve certified status.

The sustainability-platform contract uses composite keys in the material-selections map to track multiple materials per project. The verify-performance function aggregates scores and conditionally updates project status based on performance thresholds. This approach works well for consultants who need transparent documentation of their certification work.
