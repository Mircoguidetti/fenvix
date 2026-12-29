module t(input clk, input a, output logic [3:0] q); logic p; task s; p<=0; if(a) p<=1; endtask always @(posedge clk) s; always @(posedge p) q<=q+1; endmodule
