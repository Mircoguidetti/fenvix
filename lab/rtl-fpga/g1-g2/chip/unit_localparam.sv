// round 28 (external, HIGH: localparam outside the module; genera.py must stop)
// a chip with a compilation-unit localparam (outside the module), visible to the files compiled after it
localparam int TB_N = 5;
module un(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= q + d;
endmodule
