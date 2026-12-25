// top=top clocks=clk=2
module icg(input clk, en, te, output gclk); logic q; always_latch if (!clk) q = en | te; assign gclk = clk & q; endmodule
module div2n #(N=3)(input clk, rstn, input [N-1:0] sel, output logic co, output logic [N-1:0] c); always_ff @(posedge clk or negedge rstn) if (!rstn) c<='0; else c <= c+1; always_ff @(negedge clk or negedge rstn) if(!rstn) co<=0; else co<= c[sel>=N?0:sel]; endmodule
module top(input clk, arstn, en, te, input [7:0] d, input [2:0] sel, output logic [7:0] q0, q1, q2, output logic [2:0] c);
 logic g0, g1, co; logic r1, r2; always_ff @(posedge clk or negedge arstn) if (!arstn) {r2,r1}<=0; else {r2,r1}<={r1,1'b1};
 icg a(clk,en,te,g0); icg b(.clk(g0),.en(q0[0]),.te(1'b0),.gclk(g1)); div2n u(clk,r2,sel,co,c);
 always_ff @(posedge g0 or negedge r2) if (!r2) q0<=8'h55; else q0<=q0+d;
 always_ff @(posedge g1 or negedge r2) if (!r2) q1<='0; else q1<=q0^d;
 always_ff @(posedge co or negedge r2) if (!r2) q2<='0; else q2<=q2+q1;
endmodule
