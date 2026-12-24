module v_task(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg [7:0] x;
task t(input [7:0] z, output [7:0] o); reg [7:0] l; begin if (a) l = z; o = l; end endtask
always @(posedge clk) begin t(d, x); q <= x; p <= 0; end
endmodule
