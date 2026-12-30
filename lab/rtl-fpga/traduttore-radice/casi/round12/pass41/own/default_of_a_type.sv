module b1(input logic clk, rst, input logic [11:0] d, output logic [11:0] q); typedef struct packed {logic [3:0] a; logic [7:0] b;} t; t p [4]; logic [7:0] z; assign z = d[7:0];
 always_ff @(posedge clk) if (rst) p <= '{default:z}; else begin p[0] <= d; for (int i=1;i<4;i++) p[i] <= p[i-1]; end assign q = p[3]; endmodule
module b2(input logic clk, rst, input logic [7:0] d, output logic [7:0] q); typedef logic [1:0][3:0] t; t p [4]; t r; assign r = 8'h35;
 always_ff @(posedge clk) if (rst) p <= '{default:r}; else begin p[0] <= d; for (int i=1;i<4;i++) p[i] <= p[i-1]; end assign q = p[3]; endmodule
module b3(input logic clk, rst, input logic [7:0] d, output logic [7:0] q); typedef logic [1:0][3:0] t; t p [4]; logic [1:0][3:0] r; assign r = 8'h35;
 always_ff @(posedge clk) if (rst) p <= '{default:r}; else begin p[0] <= d; for (int i=1;i<4;i++) p[i] <= p[i-1]; end assign q = p[3]; endmodule
module b4(input logic clk, rst, input logic [7:0] d, output logic [7:0] q); typedef logic [1:0][3:0] t; t p [4]; t r [2]; assign r[1] = 8'h35; assign r[0]=1;
 always_ff @(posedge clk) if (rst) p <= '{default:r[1]}; else begin p[0] <= d; for (int i=1;i<4;i++) p[i] <= p[i-1]; end assign q = p[3]; endmodule
module b5(input logic clk, rst, input logic [7:0] d, output logic [7:0] q); typedef logic [1:0][3:0] t; t p [4]; 
 always_ff @(posedge clk) if (rst) p <= '{default:8'h35}; else begin p[0] <= d; for (int i=1;i<4;i++) p[i] <= p[i-1]; end assign q = p[3]; endmodule
