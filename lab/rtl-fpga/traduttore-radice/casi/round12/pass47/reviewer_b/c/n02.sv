// the same with a register file kept as an array of registers and a memory, and generate blocks with the name of an array
module n02(input logic clk, input logic [1:0] a, input logic [3:0] d, input logic e, output logic [3:0] y, z, output logic [1:0] k);
  logic [3:0] m [4]; logic [3:0] \m[2] ; logic [3:0] \m[] ; for (genvar i = 0; i < 2; i++) begin : g logic q; always_ff @(posedge clk) q <= d[i]; end logic \g[0].q ; assign k = {g[1].q, \g[0].q ^ g[0].q};
  always_ff @(posedge clk) begin if (e) m[a] <= d; \m[2] <= m[a]; \m[] <= \m[2] ; \g[0].q <= ~d[2]; end assign y = m[2], z = \m[2] ^ \m[] ;
endmodule
