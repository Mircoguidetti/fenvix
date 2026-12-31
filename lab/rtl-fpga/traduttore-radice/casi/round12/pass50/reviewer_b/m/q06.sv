module q06(input logic clk, input logic [15:0] d, input logic v, output logic [15:0] q, output logic [4:0] n);
  logic [15:0] sr[$:0]; always_ff @(posedge clk) q <= d;
endmodule
