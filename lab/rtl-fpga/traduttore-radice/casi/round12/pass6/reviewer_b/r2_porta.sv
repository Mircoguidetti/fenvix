module r2_porta(input clk, input [7:0] a, output [7:0] z, output reg [7:0] y);
 // initial in one module, constant port from another
 sub #(0) s(.i(8'h3), .o(z)); always @(posedge clk) y <= z + a;
endmodule
module sub #(parameter P=0)(input [7:0] i, output reg [7:0] o); initial o = 8'h77; always @(*) if (P) o = 0; else o = i; endmodule
