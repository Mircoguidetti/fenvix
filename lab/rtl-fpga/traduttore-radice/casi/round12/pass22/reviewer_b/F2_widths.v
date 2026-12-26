// four FIFOs of different depth: the parameters are packed in one vector, as people do in Verilog-2001
module lane(input clk, input [7:0] d, output reg [7:0] q);
  parameter SEED = 0;
  always @(posedge clk) q <= d ^ SEED;
endmodule
module t(input clk, input [7:0] d, output [31:0] q);
  parameter S0 = 17, S1 = 34, S2 = 51, S3 = 68;
  localparam SEEDS = {S3, S2, S1, S0};
  genvar i;
  generate for (i = 0; i < 4; i = i + 1) begin : g
    lane #(.SEED(SEEDS[32*i +: 32])) u(.clk(clk), .d(d), .q(q[8*i +: 8]));
  end endgenerate
endmodule
