module dec(input [1:0] m, input [1:0] n, output reg [7:0] k); always @(m) case (m) 0: k=8'h11; 1: k=8'h22; 2: k=8'h44; default: k=8'h88; endcase endmodule
module d5(input clk, input [7:0] a, output reg [7:0] y); wire [7:0] k; localparam [1:0] MD = 3; dec u(MD, 2'b0, k); reg [7:0] r; always @(k) r = k + 1; always @(posedge clk) y <= a ^ r; endmodule
