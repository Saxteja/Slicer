#!/bin/bash
set -e
set -x
set -o pipefail
set -o

cp -r $GITHUB_WORKSPACE /usr/src/Slicer

/usr/src/Slicer-build/BuildSlicer.sh

# Validate slab reconstruction regression test.
build_dir=/usr/src/Slicer-build/Slicer-build

grep "^BUILD_TESTING:" "$build_dir/CMakeCache.txt"

ctest --test-dir "$build_dir" -N \
  -R vtkMRMLSliceLogicSlabReconstructionTest

ctest --test-dir "$build_dir" \
  -R vtkMRMLSliceLogicSlabReconstructionTest \
  --output-on-failure \
  --no-tests=error

package_filepath=$(head -n1 /usr/src/Slicer-build/Slicer-build/PACKAGE_FILE.txt)
echo "package_filepath [${package_filepath}]"

mv ${package_filepath} $GITHUB_WORKSPACE/

package=$(basename $package_filepath)
echo "package [${package}]"

echo "package=$package" >> $GITHUB_OUTPUT