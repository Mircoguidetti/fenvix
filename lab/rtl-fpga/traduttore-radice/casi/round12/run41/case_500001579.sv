module case_500001579(input logic clk, rst, v, input logic [15:0] a, input logic signed [15:0] b, input logic [31:0] c, input logic [3:0] e, output logic [7:0] ox1, output logic [15:0] ox2, output logic [9:0] ox3);
logic rst_n; assign rst_n = ~rst;
logic signed [32:0] x1i; logic signed [33:0] x1r; logic signed [7:0] x1; assign x1i = 33'(c);
localparam logic signed [33:0] x1H = (1 <<< 7) - 1, x1L = -(1 <<< 7);
always_comb begin x1r = (x1i + $signed(34'(1) << (4-1))) >>> 4;  if (x1r > x1H) x1 = x1H[7:0]; else if (x1r < x1L) x1 = x1L[7:0]; else x1 = x1r[7:0]; end
logic [255:0] x2w; logic [15:0] x2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x2w <= '0; end else begin if (v) x2w <= {x2w[239:0], 16'(c >> e)} ; else if (x1[3+:1]) x2w[3'(c >> e)*16+:16] <= a; else x2w <= x2w - 256'(b); end
assign x2 = x2w[4'($signed(v))*8+:16] ^ x2w[255-:16];
logic  [3:0] x3a [2]; logic  [3:0] x3w [2]; logic signed [9:0] x3p [1:2]; logic signed [9:0] x30; assign x30 = a[5+:10];
for (genvar i=0;i<2;i++) begin : gx3 assign x3a[i] = a[10+:4] + 4'(i); assign x3w[i] = 4'({4{v}}) ^ 4'(i*3); logic signed [9:0] h; if (i == 0) assign h = x30; else assign h = x3p[i];
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x3p[i+1] <= '0; end else begin if (a[15-:1]) x3p[i+1] <= h + $signed({1'b0,x3a[i]}) * x3w[i]; end
end
logic signed [9:0] x3; assign x3 = x3p[2];
assign ox1 = x1;
assign ox2 = x2;
assign ox3 = x3;
endmodule
