// two dimensions, a wire of a module below, a place read at 2 levels, a row of lanes
module g05_s(input logic [95:0] x, output logic [1:0] k); assign k = x[40:39] + 2'd1; endmodule
module g05(input logic clk, input logic [1:0] a, input logic [95:0] d, output logic [95:0] y, z);
  logic [95:0] m [4]; logic [2:0][31:0] t [2][2]; logic [1:0] k; g05_s s(m[a], k);
  always_ff @(posedge clk) begin m[k] = d; end assign y = m[a];
  always_ff @(posedge clk) begin t[t[a[0]][a[1]][0][3]][t[a[1]][a[0]][2][7]] = d; end assign z = t[a[0]][a[1]];
endmodule
