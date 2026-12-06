# Articulated arm GLB

Run `python3 scripts/generate_arm.py` from the repository root. The generator uses the Python standard library. Godot imports the emitted GLB as a PackedScene.

The right-handed model uses +Y up, and the rest arm extends along +X. The UpperArm joint has local translation (−0.95, 0, 0) from the skeleton origin. Forearm is its only child and has local translation (+0.95, 0, 0), placing the elbow at the origin in skeleton space. Both rest bases are identity. Bind inverses are the inverse global rest translations. Positive right-handed rotation about +Z moves the forearm from +X toward +Y.

The upper arm is a teal faceted sleeve. A slate elbow overlaps the amber forearm near the pivot. The asymmetric hand and thumb aid directional comparison. Each vertex has one weight of 1.0 and three zero weights. Rigid weighting makes sense for the intentionally segmented test geometry. Godot performs skinning. Facet tints use glTF vertex colours and unlit materials for stable image analysis.
