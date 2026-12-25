module c70a(input clk, input signed [7:0] a, input [7:0] b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 always_comb case (a) inside [8'h80:8'hff]: y=1; [8'h20:8'h7e]: y=2; default: y=0; endcase assign e= a[7]?1:(a[6:5]!=0&&a!=8'h7f)?2:0; endmodule
module c71b(input clk, input signed [7:0] a, input [7:0] b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 always_comb case (a) inside 16'h00ff: y=1; 16'h0010: y=2; default: y=0; endcase assign e= a[7:0]==8'hff ?1:a[7:0]==8'h10 ?2:0; endmodule
module c72c(input clk, input signed [7:0] a, input [7:0] b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 always_comb case (a) inside [8'h80:8'hff], 8'h01: y=1; -8'sd3: y=3; default: y=0; endcase assign e= a[7]||a[7:0]==1?1:0; endmodule
module c73d(input clk, input signed [7:0] a, input [7:0] b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 always_comb case (a) inside [0:9]: y=1; [-5:-1]: y=2; [10:b]: y=3; default: y=0; endcase assign e= !a[7]&&a[7:0]<10?1:a[7]&&a[7:0]>=8'hfb ?2: !a[7]&&a[7:0]<=b || (a[7] && 0)?3:0; endmodule
module c74e(input clk, input signed [7:0] a, input [7:0] b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 assign y = a inside {[8'h80:8'hff]}; assign e=a[7]; endmodule
module c75f(input clk, input [7:0] a, input [7:0] b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 localparam LO=-4; assign y = a inside {[LO:4]}; assign e=0; endmodule
