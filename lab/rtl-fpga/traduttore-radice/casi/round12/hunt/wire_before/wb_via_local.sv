module wb_via_local(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0, z; wire [7:0] w = x + 1; always @(posedge clk) begin z = w; x = x + s; y <= z; end endmodule
