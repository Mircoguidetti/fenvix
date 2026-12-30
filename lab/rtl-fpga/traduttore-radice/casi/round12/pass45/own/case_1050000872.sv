module case_1050000872(input logic clk, rst, v, input logic [15:0] a, input logic signed [15:0] b, input logic [31:0] c, input logic [3:0] e, output logic [7:0] ox1, output logic [10:0] ox2, output logic [15:0] ox3, output logic [6:0] ox4, output logic [10:0] ox5);
logic rst_n; assign rst_n = ~rst;
logic signed [7:0] x1i; logic [7:0] x1; assign x1i = a[6+:8]; always_comb casez ({e, x1i[7]}) 5'b1???1: x1 = x1i >>> 3; 5'b????1: x1 = '0; 5'b01??0: x1 = x1i > 16 ? 16 : x1i; default: x1 = x1i; endcase
logic  [3:0] x2a [2]; logic signed [3:0] x2w [2]; logic signed [10:0] x2p [1:2]; logic signed [10:0] x20; assign x20 = 11'(v);
for (genvar i=0;i<2;i++) begin : gx2 assign x2a[i] = x1[7-:4] + 4'(i); assign x2w[i] = b[1+:4] ^ 4'(i*3); logic signed [10:0] h; if (i == 0) assign h = x20; else assign h = x2p[i];
always_ff @(posedge clk) if (rst) begin x2p[i+1] <= '0; end else begin if (x1[7-:1]) x2p[i+1] <= h + $signed({1'b0,x2a[i]}) * x2w[i]; end
end
logic signed [10:0] x2; assign x2 = x2p[2];
logic [255:0] x3w; logic [15:0] x3; always_ff @(posedge clk) if (rst) begin x3w <= '0; end else begin if (v) x3w <= {x3w[239:0], b} ; else if (v) x3w[x1[7-:3]*16+:16] <= 16'({2{x1}}); else x3w <= x3w - 256'(a); end
assign x3 = x3w[4'($signed(v))*8+:16] ^ x3w[255-:16];
typedef struct packed { logic v; logic signed [2:0] d; logic [2:0] t; } x4_t; x4_t x4q [2]; logic x4y; assign x4y = 1'(a >> e);
always_ff @(posedge clk) if (rst) begin for (int i=0;i<2;i++) x4q[i] <= '{v: 1'b0, default: '0}; end else begin for (int i=0;i<2;i++) if (x4y || !x4q[i].v) x4q[i] <= i == 0 ? x4_t'{v: v, d: c[20+:3], t: x3[1+:3]} : x4q[i-1]; end
logic [6:0] x4; assign x4 = x4q[1];
logic signed [10:0] x5t [1:7]; logic signed [7:0] x5l [4]; for (genvar i=0;i<4;i++) begin assign x5l[i] = 8'(x3 >> e) - 8'(i); assign x5t[4+i] = x5l[i]; end for (genvar i=1;i<4;i++) assign x5t[i] = x5t[2*i] - x5t[2*i+1]; logic signed [10:0] x5; assign x5 = x5t[1];
assign ox1 = x1;
assign ox2 = x2;
assign ox3 = x3;
assign ox4 = x4;
assign ox5 = x5;
endmodule
