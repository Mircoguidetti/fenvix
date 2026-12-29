module t(input clk, input a, output logic [3:0] q); struct packed {logic x; logic y;} p; always @(posedge clk) begin p.x<=0; if(a) p.x<=1; end always @(posedge p.x) q<=q+1; endmodule
