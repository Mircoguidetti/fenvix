module t(input clk, clk2, rst, input [7:0] d, input v, output logic [7:0] q, output logic r);
 logic t1, s0, s1, s2, a0,a1, tq; logic [7:0] h; 
 always_ff @(posedge clk) if (rst) begin t1<=0; h<=0; {a1,a0}<=0; end else begin {a1,a0}<={a0,tq}; if (v && t1==a1) begin t1<=~t1; h<=d; end end
 always_ff @(posedge clk2) if (rst) begin {s2,s1,s0}<=0; tq<=0; r<=0; q<=0; end else begin {s2,s1,s0}<={s1,s0,t1}; r<=s2^s1; if (s2^s1) q<=h; tq<=s2; end
endmodule
