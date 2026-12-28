module t(input clk, input [7:0] a, output logic [7:0] o); localparam P = 3; always @(P) o = 8'd3; endmodule
