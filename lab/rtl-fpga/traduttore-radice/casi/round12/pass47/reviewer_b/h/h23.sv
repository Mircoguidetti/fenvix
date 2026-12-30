module h23(input logic clk, input logic [7:0] a, output logic [7:0] y); logic [1:0] st; always_ff @(posedge clk) begin st++; y <= y + 8'(st); if (st == 2) st = 0; end endmodule
