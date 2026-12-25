module m19u(input clk, input [7:0] a, ofs, output logic [7:0] y);
 always_ff @(posedge clk) y <= (a + ofs) / a;
endmodule
module m19(input clk, input [7:0] a, output [7:0] y);
 m19u p(.clk(clk), .a(a), .ofs(8'd0), .y(y));
endmodule
