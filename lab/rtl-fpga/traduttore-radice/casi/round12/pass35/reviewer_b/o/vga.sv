module vga(input logic clk, rst, input logic [9:0] sx, sy, output logic hs, vs, de, spr, output logic [9:0] x, y, output logic [7:0] fr);
  localparam HA = 640, HF = 16, HS = 96, HB = 48, VA = 480, VF = 10, VS = 2, VB = 33, HT = HA+HF+HS+HB, VT = VA+VF+VS+VB;
  always_ff @(posedge clk) if (rst) begin x <= 0; y <= 0; fr <= 0; end
    else if (x == HT-1) begin x <= 0; if (y == VT-1) begin y <= 0; fr <= fr + 1; end else y <= y + 1; end else x <= x + 1;
  assign hs = ~(x >= HA+HF && x < HA+HF+HS); assign vs = ~(y >= VA+VF && y < VA+VF+VS); assign de = x < HA && y < VA;
  assign spr = de && x - sx < 16 && y - sy < 16;
endmodule
