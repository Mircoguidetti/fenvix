module d4(input logic clk,rst, input logic [1:0] sel, input logic [7:0] d, output logic [7:0] q0,q1, output logic ok);
 // clock diviso scelto, con mux senza glitch
 logic [1:0] dv; always_ff @(posedge clk or posedge rst) if (rst) dv<=0; else dv<=dv+1; logic s0,s1; wire c0=clk, c1=dv[0];
 always_ff @(negedge c0 or posedge rst) if (rst) s0<=0; else s0<=!sel[0]&!s1; always_ff @(negedge c1 or posedge rst) if (rst) s1<=0; else s1<=sel[0]&!s0;
 wire co=(c0&s0)|(c1&s1); always_ff @(posedge co) q0<=d; always_ff @(posedge clk) q1<=q0; assign ok=s0^s1;
endmodule
