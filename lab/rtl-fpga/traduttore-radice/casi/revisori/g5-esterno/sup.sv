module q(input clk, input d, output reg k, output y);
 supply1 vdd; tri1 t; wire u;
 assign y = d & vdd & t;
 always @(posedge clk) k <= d ^ vdd ^ u;
endmodule
