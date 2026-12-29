module t(input logic clk, rst_n, clr, v, input logic signed [15:0] a, input logic signed [7:0] b, input logic [4:0] sh, output logic signed [7:0] y, output logic signed [31:0] acc);
 function automatic logic signed [7:0] sat(input logic signed [31:0] x); if (x > 127) return 127; if (x < -128) return -128; return x[7:0]; endfunction
 logic signed [23:0] p; logic vp; wire signed [32:0] s = acc + p;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin p<=0; vp<=0; acc<=0; end else begin vp<=v; if (v) p <= a*b; if (clr) acc<=0; else if (vp) acc <= (s[32]!=s[31]) ? (s[32]?32'sh80000000:32'sh7fffffff) : s[31:0]; end
 wire signed [31:0] r = (acc + (32'sd1 <<< (sh==0?0:sh-1))) >>> sh; assign y = sat(r);
endmodule
