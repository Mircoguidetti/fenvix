module m1 #(parameter N=8)(input logic clk, rst_n, en, input logic [7:0] x, output logic [7:0] y, output logic [N:0] v); // a line of registers with a loop, and valid bits
 logic [7:0] h [0:N]; assign h[0]=x; assign v[0]=en; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i=0;i<N;i++) h[i+1]<='0; v[N:1]<='0; end else begin for (int i=0;i<N;i++) if (v[i]) h[i+1]<=h[i]+1; v[N:1]<=v[N-1:0]; end assign y=h[N]; endmodule
module m2(input logic clk, input logic [7:0] d, input logic vi, output logic [7:0] o, output logic vo); // fields of a structure
 typedef struct packed {logic valid; logic [7:0] data; logic par;} t; t s; assign s.par = ^s.data ^ vi; always_ff @(posedge clk) begin s.data <= d ^ {8{s.par}}; s.valid <= vi; end assign o=s.data, vo=s.valid^s.par; endmodule
module m3(input logic clk, input logic [2:0] a, input logic [7:0] d, output logic [7:0] y); // written at a place that moves, and wired: both write h[0] -> it must stop
 logic [7:0] h [0:7]; assign h[0]=d; always_ff @(posedge clk) h[a]<=d; assign y=h[a]; endmodule
module m4(input logic clk, input logic d, output logic [3:0] y); // a bit of it is a clock
 logic [2:0] h; assign h[0]=clk; always_ff @(posedge h[0]) h[1]<=d; always_ff @(posedge h[1]) h[2]<=~h[2]; assign y=h; endmodule
module m5(input logic clk, input logic [7:0] d, output logic [7:0] y); // with = on the edge
 logic [7:0] h [0:3]; assign h[0]=d; always @(posedge clk) begin h[3]=h[2]; h[2]=h[1]; h[1]=h[0]; end assign y=h[3]; endmodule
module m6(input logic clk, clk2, input logic [7:0] d, output logic [7:0] y); // two clocks and a latch
 logic [7:0] h [0:3]; assign h[0]=d; always_ff @(posedge clk) h[1]<=h[0]; always_ff @(posedge clk2) h[2]<=h[1]; always_latch if (!clk) h[3]=h[2]; assign y=h[3]; endmodule
module m7(input logic clk, input logic [3:0][7:0] a, b, input logic [1:0] rs, output logic [3:0][7:0] o); // a grid of cells with everything in the same module
 logic [7:0] h [4][5], v [5][4], ac [4][4]; for (genvar i=0;i<4;i++) begin assign h[i][0]=a[i]; assign v[0][i]=b[i]; for (genvar j=0;j<4;j++) always_ff @(posedge clk) begin h[i][j+1]<=h[i][j]; v[i+1][j]<=v[i][j]; ac[i][j]<=ac[i][j]+h[i][j]*v[i][j]; end end always_ff @(posedge clk) for (int j=0;j<4;j++) o[j]<=ac[rs][j]; endmodule
module m8(input logic clk, input logic [7:0] d, output logic [7:0] y); // a value at the beginning
 logic [7:0] h [0:3]; initial h[2]=8'h55; assign h[0]=d; always_ff @(posedge clk) begin h[1]<=h[0]; h[2]<=h[1]; h[3]<=h[2]; end assign y=h[3]; endmodule
module m9(input logic clk, input logic [7:0] d, input logic [1:0] s, output logic [15:0] y); // part of an element is a wire, part a register -> it must stop for an array
 logic [7:0] h [0:1]; assign h[0][3:0]=d[3:0]; always_ff @(posedge clk) h[0][7:4]<=d[7:4]; always_ff @(posedge clk) h[1]<=h[0]; assign y={h[1],h[0]}; endmodule
module m10(input logic clk, en, input logic [31:0] d, output logic [31:0] y); // an ascending range, bits never written, and a comb process with a loop
 logic [0:39] h; always_comb for (int i=0;i<8;i++) h[i]=d[i]^d[31-i]; always_ff @(posedge clk) if (en) h[8:31]<=h[0:23]+d[31:8]; assign y=h[4:35]; endmodule
module m11(input logic clk, input logic [7:0] d, output logic [7:0] y [0:3]); // the port itself
 assign y[0]=d; always_ff @(posedge clk) for (int i=1;i<4;i++) y[i]<=y[i-1]; endmodule
module m12(input logic clk, input logic [7:0] d, output logic [7:0] y); // the wires depend on the registers, and the other way round
 logic [7:0] h [0:7]; for (genvar i=0;i<4;i++) begin assign h[2*i]= i==0 ? d : h[2*i-1]^8'(i); always_ff @(posedge clk) h[2*i+1]<=h[2*i]+1; end assign y=h[7]; endmodule
module m13(input logic clk, input logic [7:0] d, input logic [6:0] a, output logic [7:0] y); // many
 logic [7:0] h [0:100]; assign h[0]=d; for (genvar i=0;i<100;i++) always_ff @(posedge clk) h[i+1]<=h[i]; assign y=h[a]; endmodule
