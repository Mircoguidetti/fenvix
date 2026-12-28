module t(input clk, input [7:0] a, output logic [7:0] o); localparam [7:0] w = 3; always @(w) o = a; endmodule
