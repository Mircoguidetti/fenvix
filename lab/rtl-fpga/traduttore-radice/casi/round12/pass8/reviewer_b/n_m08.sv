module t(input clk, input [2:0] d, output [3:0] o, output [7:0] p);
 // verilator lint_off UNOPTFLAT
 logic [3:0] a; wire logic [3:0] b = signed'(a) >>> 2; assign a={d,b[3]}; assign o=a;
 logic [7:0] s; assign s={signed'(-{2'b0,s[1:0]})>>>2, s[7:6], d[1:0]}; assign p=s;
endmodule
