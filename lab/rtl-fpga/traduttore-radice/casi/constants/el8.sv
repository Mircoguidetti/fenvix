module el8(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function automatic [7:0] f(input [7:0] n); case (n[1:0]) 2'd1: f = 8'd9; 2'd2: f = n; endcase endfunction localparam [7:0] K = f(2), L = f(5); always @(posedge clk) q <= {K, L} + d;
endmodule
