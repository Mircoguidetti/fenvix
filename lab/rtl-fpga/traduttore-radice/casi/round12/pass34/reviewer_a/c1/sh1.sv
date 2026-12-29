module s(input en = 1'b1, input clk, d, output logic q); always_ff @(posedge clk) if (en) q <= d; endmodule
module t(input clk, d, output q, q2, q3); logic off = 1'b0; wire w; logic v;
 s u(.en(off),.clk,.d,.q); s u2(.en(w),.clk,.d,.q(q2)); s u3(.en(v),.clk,.d,.q(q3)); endmodule
