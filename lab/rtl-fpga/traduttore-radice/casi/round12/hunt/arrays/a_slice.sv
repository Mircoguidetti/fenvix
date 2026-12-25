module a_slice(input clk, input [1:0] i, input [7:0] d, output [7:0] o);
  logic [7:0] m [0:7], n [0:3];
  always_ff @(posedge clk) begin m[0:3] <= n; m[4] <= d; n[i] <= d; n[1:2] <= m[4:5]; end
  assign o = m[i] ^ n[i];
endmodule
