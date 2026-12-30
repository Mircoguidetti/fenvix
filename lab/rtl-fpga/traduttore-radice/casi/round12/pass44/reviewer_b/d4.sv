module dec(input [1:0] m, input [1:0] n, output reg [7:0] k); always @(m) case (m) 0: k=8'h11; 1: k=8'h22; 2: k=8'h44; default: k=8'h88; endcase endmodule
module d4(input clk, input [7:0] a, output reg [7:0] y); wire [7:0] k; wire [1:0] md = {a[0] & ~a[0], 1'b1}; dec u(md, 2'b0, k); always @(posedge clk) y <= a ^ k; endmodule
