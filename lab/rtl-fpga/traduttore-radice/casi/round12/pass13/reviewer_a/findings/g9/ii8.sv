module ii8(input clk, input [7:0] a, output logic [7:0] y, z); logic [7:0] x; wire [7:0] n = x + 3; always @(posedge clk) begin x = x + a; y = n; end assign z = x; endmodule
