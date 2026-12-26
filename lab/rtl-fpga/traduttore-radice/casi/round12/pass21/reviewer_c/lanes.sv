// eight lanes, each one starts from the next number of a xorshift generator (three steps for each number)
module lane #(parameter logic [31:0] SEED = 1)(input clk, input rst, input [31:0] d, output logic [31:0] q);
 always_ff @(posedge clk) if (rst) q <= SEED; else q <= q ^ d; endmodule
module t(input clk, input rst, input [31:0] d, output [31:0] o);
 localparam logic [31:0] S0 = 32'h1234_5678;
 localparam logic [31:0] A1 = S0 ^ (S0 << 13), B1 = A1 ^ (A1 >> 17), S1 = B1 ^ (B1 << 5);
 localparam logic [31:0] A2 = S1 ^ (S1 << 13), B2 = A2 ^ (A2 >> 17), S2 = B2 ^ (B2 << 5);
 localparam logic [31:0] A3 = S2 ^ (S2 << 13), B3 = A3 ^ (A3 >> 17), S3 = B3 ^ (B3 << 5);
 localparam logic [31:0] A4 = S3 ^ (S3 << 13), B4 = A4 ^ (A4 >> 17), S4 = B4 ^ (B4 << 5);
 localparam logic [31:0] A5 = S4 ^ (S4 << 13), B5 = A5 ^ (A5 >> 17), S5 = B5 ^ (B5 << 5);
 localparam logic [31:0] A6 = S5 ^ (S5 << 13), B6 = A6 ^ (A6 >> 17), S6 = B6 ^ (B6 << 5);
 localparam logic [31:0] A7 = S6 ^ (S6 << 13), B7 = A7 ^ (A7 >> 17), S7 = B7 ^ (B7 << 5);
 localparam logic [31:0] A8 = S7 ^ (S7 << 13), B8 = A8 ^ (A8 >> 17), S8 = B8 ^ (B8 << 5);
 wire [31:0] q [8];
 lane #(.SEED(S1 + 32'd1)) u0(clk, rst, d, q[0]);
 lane #(.SEED(S2 + 32'd1)) u1(clk, rst, d, q[1]);
 lane #(.SEED(S3 + 32'd1)) u2(clk, rst, d, q[2]);
 lane #(.SEED(S4 + 32'd1)) u3(clk, rst, d, q[3]);
 lane #(.SEED(S5 + 32'd1)) u4(clk, rst, d, q[4]);
 lane #(.SEED(S6 + 32'd1)) u5(clk, rst, d, q[5]);
 lane #(.SEED(S7 + 32'd1)) u6(clk, rst, d, q[6]);
 lane #(.SEED(S8 + 32'd1)) u7(clk, rst, d, q[7]);
 assign o = q[0]^q[1]^q[2]^q[3]^q[4]^q[5]^q[6]^q[7];
endmodule
