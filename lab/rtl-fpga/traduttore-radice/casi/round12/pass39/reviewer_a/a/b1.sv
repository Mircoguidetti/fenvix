module b1(input logic clk, input logic [7:0] d, input logic [3:0] s, output logic [7:0] y); // read outside array of 5
 logic [7:0] h [0:4]; assign h[0]=d; always_ff @(posedge clk) for(int i=0;i<4;i++) h[i+1]<=h[i]; assign y=h[s]; endmodule
module b1t(input logic clk, input logic [7:0] d, input logic [3:0] s, output logic [7:0] y);
 logic [7:0] h [0:4], r[1:4]; assign h[0]=d; for(genvar i=1;i<5;i++) assign h[i]=r[i]; always_ff @(posedge clk) for(int i=0;i<4;i++) r[i+1]<=h[i]; assign y=h[s]; endmodule
module b2(input logic clk, clk2, input logic [7:0] d, output logic [7:0] y); // one register written on two clocks
 logic [7:0] h [0:2]; assign h[0]=d; always @(posedge clk) h[1]<=h[0]; always @(posedge clk2) h[1]<=h[2]; always @(posedge clk) h[2]<=h[1]; assign y=h[1]^h[2]; endmodule
module b2t(input logic clk, clk2, input logic [7:0] d, output logic [7:0] y);
 logic [7:0] h [0:2]; logic [7:0] r [1:2]; assign h[0]=d; assign h[1]=r[1]; assign h[2]=r[2]; always @(posedge clk) r[1]<=h[0]; always @(posedge clk2) r[1]<=h[2]; always @(posedge clk) r[2]<=h[1]; assign y=h[1]^h[2]; endmodule
module b3(input logic clk, input logic [7:0] d, output logic [7:0] y, z); // clocked blocking reader races
 logic [7:0] h [0:2]; assign h[0]=d; always @(posedge clk) h[1]<=h[0]; always @(posedge clk) h[2]<=h[1]; wire ck2=clk; always @(posedge ck2) z<=h[1]; assign y=h[2]; endmodule
module b3t(input logic clk, input logic [7:0] d, output logic [7:0] y, z);
 logic [7:0] h [0:2], r[1:2]; assign h[0]=d; assign h[1]=r[1]; assign h[2]=r[2]; always @(posedge clk) r[1]<=h[0]; always @(posedge clk) r[2]<=h[1]; wire ck2=clk; always @(posedge ck2) z<=h[1]; assign y=h[2]; endmodule
module b4(input logic clk, input logic [7:0] d, output logic [7:0] y); // always @(h...) list on it
 logic [7:0] h [0:2]; assign h[0]=d; always @(posedge clk) begin h[1]<=h[0]; h[2]<=h[1]; end always @(h[2]) y=h[2]+1; endmodule
module b5(input logic clk, input logic [7:0] d, output logic [7:0] y); // incomplete list
 logic [7:0] h [0:2]; assign h[0]=d; always @(posedge clk) begin h[1]<=h[0]; h[2]<=h[1]; end wire [7:0] w=h[1]; always @(w) y=h[2]+w; endmodule
module b5t(input logic clk, input logic [7:0] d, output logic [7:0] y);
 logic [7:0] h [0:2], r[1:2]; assign h[0]=d;assign h[1]=r[1]; assign h[2]=r[2];  always @(posedge clk) begin r[1]<=h[0]; r[2]<=h[1]; end wire [7:0] w=h[1]; always @(w) y=h[2]+w; endmodule
module b6(input logic clk, input logic [2:0] s, input logic [7:0] d, output logic [7:0] y); // non zero-based packed vector, moving read
 logic [11:4] h; assign h[4]=d[0]; always_ff @(posedge clk) h[11:5]<=d[7:1]^h[10:4]; assign y={7'b0,h[s]}^h; endmodule
module b6t(input logic clk, input logic [2:0] s, input logic [7:0] d, output logic [7:0] y);
 logic [11:4] h; logic [11:5] r; assign h[4]=d[0]; assign h[11:5]=r; always_ff @(posedge clk) r<=d[7:1]^h[10:4]; assign y={7'b0,h[s]}^h; endmodule
module b7(input logic clk, input logic [7:0] d, output logic [7:0] y); // zero of x at the beginning: never reset
 logic [7:0] h [0:2]; assign h[0]=d; always_ff @(posedge clk) begin h[1]<=h[1]+h[0]; h[2]<=h[1]; end assign y=h[2]; endmodule
module b7t(input logic clk, input logic [7:0] d, output logic [7:0] y);
 logic [7:0] h [0:2], r[1:2]; assign h[0]=d; assign h[1]=r[1]; assign h[2]=r[2]; always_ff @(posedge clk) begin r[1]<=r[1]+h[0]; r[2]<=h[1]; end assign y=h[2]; endmodule
module b8(input logic clk, input logic [1:0] s, input logic [7:0] d, output logic [7:0] y); // write to a place past the end
 logic [7:0] h [0:4]; assign h[0]=d; always_ff @(posedge clk) h[3'd3+s]<=h[0]; assign y=h[4]^h[3]; endmodule
module b8t(input logic clk, input logic [1:0] s, input logic [7:0] d, output logic [7:0] y);
 logic [7:0] h [0:2], r [3:4]; assign h[0]=d; always_ff @(posedge clk) r[3'd3+s]<=h[0]; assign y=r[4]^r[3]; endmodule
module b9(input logic clk, input logic [7:0] d, output logic [7:0] y); // function reading h as global
 logic [7:0] h [0:2]; assign h[0]=d; function automatic [7:0] g(input int k); return h[k]^8'h5a; endfunction always_ff @(posedge clk) begin h[1]<=g(0); h[2]<=g(1); end assign y=g(2); endmodule
module b10(input logic clk, input logic [7:0] d, output logic [7:0] y); // task writing it with <=
 logic [7:0] h [0:2]; assign h[0]=d; task t(input int k); h[k]<=h[k-1]; endtask always @(posedge clk) begin t(1); t(2); end assign y=h[2]; endmodule
module b11(input logic clk, input logic [7:0] d, output logic [7:0] y); // delay zero nba in comb
 logic [7:0] h [0:2]; always_comb h[0]=d; always @* h[1]<=h[0]; always_ff @(posedge clk) h[2]<=h[1]; assign y=h[2]; endmodule
module b12(input logic clk, input logic [7:0] d, output logic [7:0] y); // initial in decl
 logic [7:0] h [0:2] = '{default:8'h11}; assign h[0]=d; always_ff @(posedge clk) begin h[1]<=h[0]; h[2]<=h[1]; end assign y=h[2]; endmodule
module b13(input logic clk, input logic [7:0] d, output logic [7:0] y); // assignment to one bit of an element by index
 logic [7:0] h [0:2]; assign h[0]=d; always_ff @(posedge clk) begin for(int i=0;i<8;i++) h[1][i]<=h[0][7-i]; {h[2][3:0],h[2][7:4]}<=h[1]; end assign y=h[2]; endmodule
module b14(input logic clk, input logic [7:0] d, output logic [7:0] y); // two-level hierarchy, instance output drives h[0]
 logic [7:0] h [0:2]; sub u(.a(d),.b(h[0])); always_ff @(posedge clk) begin h[1]<=h[0]; h[2]<=h[1]; end assign y=h[2]; endmodule
module b15(input logic clk, input logic [7:0] d, output logic [7:0] y); // instance registers on some elements, logic on other elements
 logic [7:0] h [0:4]; assign h[0]=d; for(genvar i=0;i<4;i++) rg u(.clk,.a(h[i]),.b(h[i+1])); assign y=h[4]; endmodule
module sub(input logic [7:0] a, output logic [7:0] b); assign b=a+1; endmodule
module rg(input logic clk, input logic [7:0] a, output logic [7:0] b); always_ff @(posedge clk) b<=a; endmodule
