module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m1[4]; logic [7:0] m[14]; logic [7:0] m__BRA__1__KET__; always_ff @(posedge clk) begin m1[i[1:0]]<=a; m[j]<=b; m__BRA__1__KET__<=a+b; end assign y={m1[1],m[1],m[13-2],m__BRA__1__KET__}; logic [7:0] n1,n2,n3; always_ff @(posedge clk) begin if(i[1:0]==1) n1<=a; if(j==1) n2<=b; n3<=a+b; end assign r={n1,n2,8'd0,n3};

endmodule
