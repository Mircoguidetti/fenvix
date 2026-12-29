module a1(input logic clk, input logic [7:0] d, input logic [1:0] s, output logic [7:0] y); // moving clocked write with an offset, wired 0
 logic [7:0] h [0:4]; assign h[0]=d; always_ff @(posedge clk) h[s+3'd1]<=h[s]; assign y=h[s+1]; endmodule
module a2(input logic clk, input logic [7:0] d, input logic [2:0] s, output logic [7:0] y); // guarded moving write
 logic [7:0] h [0:7]; assign h[0]=d; always_ff @(posedge clk) if (s!=0) h[s]<=d; assign y=h[s]; endmodule
module a3(input logic clk, en, input logic [7:0] d, output logic [7:0] y); // latch in part
 logic [7:0] h [0:2]; always_latch if (en) h[0]=d; always_ff @(posedge clk) h[1]<=h[0]; always_ff @(negedge clk) h[2]<=h[1]; assign y=h[2]^h[0]; endmodule
module a4(input logic clk, input logic signed [7:0] d, output logic signed [15:0] y); // signed
 logic signed [7:0] h [0:2]; assign h[0]=d; always_ff @(posedge clk) begin h[1]<=h[0]>>>1; h[2]<=h[1]>>>1; end assign y=h[2]*h[0]; endmodule
module a5(input logic clk, input logic [7:0] d, output logic [7:0] y); // element never written, read
 logic [7:0] h [0:3]; assign h[0]=d; always_ff @(posedge clk) h[1]<=h[0]; assign y=h[3]|h[1]; endmodule
module a6(input logic clk, input logic [7:0] d, input logic [1:0] s, output logic [7:0] y); // descending range and offset
 logic [7:0] h [9:6]; assign h[9]=d; always_ff @(posedge clk) for (int i=8;i>=6;i--) h[i]<=h[i+1]; assign y=h[6+s]; endmodule
module a7(input logic clk, en, input logic d, output logic [3:0] y); // gated clock out of the variable
 logic [3:0] h; assign h[0]=en; assign h[3]=d; always_ff @(posedge clk) h[1]<=h[0]; wire g = clk & h[1]; always_ff @(posedge g) h[2]<=h[3]; assign y=h; endmodule
module a8(input logic clk, input logic [7:0] d, output logic [7:0] y); // partial NBA to an element, with other bits of it never written
 logic [7:0] h [0:2]; assign h[0]=d; always_ff @(posedge clk) begin h[1][3:0]<=h[0][3:0]; h[2]<=h[1]; end assign y=h[2]; endmodule
module a9(input logic clk, rst_n, input logic [7:0] d, output logic [7:0] y); // async reset from variable
 logic [2:0] r; assign r[0]=rst_n; always_ff @(posedge clk or negedge rst_n) if(!rst_n) r[2:1]<=0; else r[2:1]<=r[1:0]; logic [7:0] q; always_ff @(posedge clk or negedge r[2]) if(!r[2]) q<=0; else q<=d; assign y=q; endmodule
module a10(input logic clk, rst_n, input logic [7:0] d, output logic [7:0] y); // the same through a wire
 logic [2:0] r; assign r[0]=1; always_ff @(posedge clk or negedge rst_n) if(!rst_n) r[2:1]<=0; else r[2:1]<=r[1:0]; wire rs=r[2]; logic [7:0] q; always_ff @(posedge clk or negedge rs) if(!rs) q<=0; else q<=d; assign y=q; endmodule
module a11(input logic clk, input logic [7:0] d, output logic [7:0] y); // delay in wire half from register half with function
 function automatic [7:0] f(input [7:0] a); return a*3; endfunction
 logic [7:0] h [0:5]; assign h[0]=d; assign h[2]=f(h[1]); assign h[4]=f(h[3]); always_ff @(posedge clk) begin h[1]<=h[0]; h[3]<=h[2]; h[5]<=h[4]; end assign y=h[5]; endmodule
module a12(input logic clk, input logic [7:0] d, output logic [31:0] y); // unpacked struct array
 typedef struct {logic [7:0] a; logic [7:0] b;} t; t s [0:2]; assign s[0].a=d; assign s[0].b=~d; always_ff @(posedge clk) begin s[1]<=s[0]; s[2]<=s[1]; end assign y={s[2].a,s[2].b,s[1].a,s[0].b}; endmodule
module a13(input logic clk, input logic [7:0] d, output logic [31:0] y); // packed struct array
 typedef struct packed {logic [7:0] a; logic [7:0] b;} t; t s [0:2]; always_comb begin s[0]='0; s[0].a=d; s[0].b=~d; end always_ff @(posedge clk) begin s[1]<=s[0]; s[2].b<=s[1].a; s[2].a<=s[1].b; end assign y={s[2],s[1].a,s[0].b}; endmodule
module a14(input logic clk, input logic [7:0] d, output logic [7:0] y); // whole assignment pattern to a slice
 logic [7:0] h [0:3]; assign h[0]=d; always_ff @(posedge clk) h[1:3]<=h[0:2]; assign y=h[3]; endmodule
module a15(input logic clk, input logic [599:0] d, output logic [599:0] y); // wide bits
 logic [2399:0] h; assign h[599:0]=d; always_ff @(posedge clk) h[2399:600]<=h[1799:0]; assign y=h[2399:1800]; endmodule
