module q6(input clk, input [7:0] x, input [7:0] z, output reg [7:0] y); reg [7:0] g=0; always @(posedge clk) g<=z; function [7:0] f1(input [7:0] k); f1=k+g; endfunction always @(x) y=f1(x); endmodule
module q7(input clk, input [7:0] x, input [7:0] z, output reg [7:0] y); reg [7:0] g=0; always @(posedge clk) g<=z; always @(x) y=x+g; endmodule
module q8(input clk, input [7:0] x, input [7:0] z, output reg [7:0] y); reg [7:0] g=0, h=0; always @(posedge clk) begin g<=z; h<=x; end function [7:0] f1(input [7:0] k); f1=k+g; endfunction always @(h) y=f1(h); endmodule
module q9(input clk, input [7:0] x, input [7:0] z, output reg [7:0] y); reg [7:0] g=0, h=0; always @(posedge clk) begin g<=z; h<=x; end task f1(input [7:0] k); y=k+g; endtask always @(h) f1(h); endmodule
