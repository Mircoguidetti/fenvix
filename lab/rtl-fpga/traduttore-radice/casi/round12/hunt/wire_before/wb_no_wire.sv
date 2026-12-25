module wb_no_wire(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; always @(posedge clk) begin y <= x + 1; x = x + s; end endmodule
