module dec(input [1:0] m, input [1:0] n, output reg [7:0] k); always @(m) case (m) 0: k=8'h11; 1: k=8'h22; 2: k=8'h44; default: k=8'h88; endcase endmodule
module d3(input clk, input [1:0] c, input [7:0] a, output reg [7:0] y, z); wire [7:0] k [2]; dec u(2'b00, 2'b0, k[0]); dec v(c, 2'b0, k[1]); always @(posedge clk) begin y <= a ^ k[0]; z <= a ^ k[1]; end endmodule
