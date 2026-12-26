module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam int A=-7/2,B=-7%3,C=-7>>>1,D=7/-2,E=7%-3; localparam F2=-7>>1; localparam logic signed [79:0] G=-80'sd1000000000000000000000, H=80'sd7, I=G/H, J=G%H, K=G>>>3; assign y={4'(A),4'(B),4'(C),4'(D),4'(E),F2[31:28],8'(I),8'(J),16'(K)}; 
logic signed [79:0] g; always_comb begin g=-80'sd1000000000000000000000; r={4'hd,4'hf,4'hc,4'hd,4'h1,4'h7,8'(-80'(80'd1000000000000000000000/7)),8'(-80'(80'd1000000000000000000000%7)),16'(~((80'd1000000000000000000000-1)>>3))}; end

endmodule
