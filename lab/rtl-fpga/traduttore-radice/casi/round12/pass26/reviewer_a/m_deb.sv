module deb(input clk, d, output logic q); logic [2:0] sh = '0; always @(posedge clk) begin sh = {sh[1:0], d}; if (&sh) q = 1; else if (~|sh) q = 0; end endmodule
