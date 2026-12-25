module a_oob_npo2(input clk, input [2:0] i, k, input [15:0] d, output [15:0] o, output [3:0] n);
  logic [15:0] m [0:5];
  always_ff @(posedge clk) begin m[i] <= d; m[k][7:4] <= 4'hf; end
  assign o = m[k]; assign n = m[i][11:8];
endmodule
