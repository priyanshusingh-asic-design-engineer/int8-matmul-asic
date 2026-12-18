# Day 2 - INT8 Matrix Multiplier Architecture

## 1. Project Specification
- Matrix dimensions: 8x8
- Input: Signed INT8
- Output: Signed INT32
- Operation: Matrix multiplication

## 2. Architecture
- 8x8 Processing Element array
- 64 MAC units
- Output-stationary broadcast architecture
- 8 computation cycles

## 3. Datapath Width
- Input operand: 8 bits
- Multiplier output: 16 bits
- Accumulator: 19 bits
- Output interface: 32 bits

## 4. Storage
- Matrix A: 64x8 bits
- Matrix B: 64x8 bits
- Accumulator array: 64x19 bits
- A and B write-valid bitmaps: 64 bits each

## 5. Input/Output Interface
Document all interface signals and address mapping.

## 6. Controller
- IDLE
- COMPUTE

## 7. Pipeline Strategy
- Single-cycle MAC datapath
- No internal pipeline stages initially
- Initial clock target: 100 MHz

## 8. Timing Endpoints
- Matrix input registers
- MAC accumulator registers
- Control registers
- Output interface
