module d1(input clk, input [7:0] a, b, input [2:0] s, output logic [7:0] x, y, z, output logic [15:0] w, output logic f, g);
 function [7:0] acc(input [7:0] v); reg [7:0] keep; begin keep = v ^ 8'h5a; acc = keep + v; end endfunction
 let mx(p,q) = (p>q)?p:q; logic [3:0][7:0] r; task automatic rot(inout logic [3:0][7:0] q, input int k); for (int i=0;i<k;i++) q = {q[2:0],q[3]}; endtask
 always_ff @(posedge clk) begin automatic logic [3:0][7:0] t; t=r; t[s[1:0]] += a; if (s[2]) rot(t, 1); else rot(t, 2); r<=t; end
 assign x = mx(a,b); assign y = acc(r[s[1:0]]); assign w = {<<4{a,b}}; assign z = {<<{r[1]}}; assign f = a inside {[8'd100:8'd120], b}; assign g = a ==? 8'b1x0x_x01x; endmodule
