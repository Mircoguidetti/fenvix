module t(input clk, input [99:0] a, output logic [7:0] o, output logic [99:0] p); wire [99:0] w = a & ~a; always @(w) begin o = 8'd3; p = {25{4'h5}}; end endmodule
