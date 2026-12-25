module st2(input clk, s, a, input [2:0] t, output logic o, output w, v, x, y, output tri u);
supply1 k; supply0 [1:0] g;
pullup(v); bufif1(v, a, s); assign x = t == 3'b10x; assign u = s ? a : 1'bz; assign y = u === 1'bz;
endmodule
