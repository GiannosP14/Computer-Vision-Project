# Satellite Image Change Detector System
A MATLAB-based computer vision system for analyzing satellite imagery time series to detect and quantify landscape changes over time. This project focuses on landscape classification and change detection across multiple land cover types including water bodies, glaciers, vegetation, urban areas, and barren land offering different types of visualization for the detected changes.

## Features

- **Multi-temporal Satellite Image Analysis**: Process time series of satellite images to track changes over time
- **Semantic Landscape Classification**: Classify landscapes into 5 categories (Water, Glacier, Vegetation, Urban, Barren Land)
- **Change Detection & Visualization**: Generate heatmaps showing areas of change between time periods
- **Image Preprocessing Pipeline**: Automated alignment, contrast enhancement, and border cropping
- **Interactive MATLAB Apps**: User-friendly GUIs for easy analysis workflow
- **Multiple Analysis Modes**:
  - Difference analysis (comparing first and last images)
  - Time-lapse visualization
  - Speed of change calculation
  - Area change quantification

## Installation

### Prerequisites
- MATLAB R2025a
- Computer Vision Toolbox
- Image Processing Toolbox

### Setup
1. Clone this repository:
   ```bash
   git clone https://gitlab.lrz.de/go57mij/computervisionss25.git
   cd computervisionss25
   ```

2. Open MATLAB and navigate to the project directory

3. Add the project folder and subfolders to your MATLAB path:
   ```matlab
   addpath(genpath('.'))
   ```
4. Click the Finalv3.mlapp file and wait for MATLAB to open the application. After that click on the start button (located up right) and you will have the app running


## Usage

### Quick Start with MATLAB Apps

The easiest way to use the system is through the interactive MATLAB applications:

1. **Launch the main application**:
   ```matlab
   Finalv3  % Opens the main GUI application
   ```

2. **Select your image dataset** through the GUI interface. (You can try chosing satelite captures from a location in different time periods)

3. **Choose analysis mode**:
   - Speed of change
   - Landscape highlight
   - Size of changed area

4. **Choose visualization mode**:
   - Difference image
   - Time Lapse
   - Brightness change

5. **Let the system showcase the output**:


## Core Functions

### Preprocessing
- `preprocessImages()`: Main preprocessing pipeline
- `preprocessToColor()`: Color enhancement and normalization
- `preprocessToGrayscale()`: Grayscale conversion with contrast matching
- `transformToReference()`: Image alignment using feature matching
- `cropImageBorders()`: Remove borders and artifacts

### Classification & Analysis
- `classify_landscape()`: Main landscape classification function
- `classify_single_landscape_highlight()`: Single image classification
- `get_area_changes()`: Quantify area changes between time periods
- `get_speed_of_change()`: Calculate rate of landscape change
- `landscape_heatmap()`: Generate change visualization heatmaps

### Utility Functions
- `sort_filenames_chronologically()`: Sort images by date
- `calculateDateInterval()`: Calculate time intervals
- `get_month_index()`: Extract month information

## Project Structure

```
computervisionss25/
├── README.md
├── Finalv3.mlapp              # Main MATLAB App
├── classify_landscape.m       # Core classification function
├── preprocessImages.m         # Image preprocessing pipeline
├── get_area_changes.m         # Change detection analysis
└── landscape_heatmap.m        # Visualization functions
```

## Examples

### Example 1: Deforestation Analysis
Track rainforest loss in the Brazilian Amazon:
```matlab
% Load Amazon rainforest images
[aligned, alignedRGB] = preprocessImages(amazonImages);
[vegMaps, rates] = classify_landscape(alignedRGB, "difference", "Vegetation");
```

### Example 2: Glacier Retreat
Monitor Columbia Glacier retreat:
```matlab
[glacierMaps, retreatRate] = classify_landscape(glacierImages, "timelapse", "Glacier");
```

### Example 3: Urban Expansion
Analyze Dubai's rapid urban development:
```matlab
[urbanMaps, expansionRate] = classify_landscape(dubaiImages, "difference", "Urban");
```

## Classification Categories

The system classifies pixels into five main landscape types:

1. **Water** (Blue): Oceans, lakes, rivers
2. **Glacier/Ice** (White): Snow cover, glaciers, ice sheets
3. **Vegetation** (Green): Forests, grasslands, agricultural areas
4. **Urban** (Gray): Cities, buildings, infrastructure
5. **Barren Land** (Brown): Deserts, bare soil, rocky terrain
