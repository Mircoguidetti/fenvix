module xd(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 assign o = 8'(d inside {[8'h10:8'h1f], 8'b1x1x0000});
endmodule
