module case_500002299(input logic clk, rst, v, input logic [15:0] a, input logic signed [15:0] b, input logic [31:0] c, input logic [3:0] e, output logic [3:0] ox1, output logic [1:0] ox1i, output logic [15:0] ox2, output logic [15:0] ox3, output logic [15:0] ox4, output logic [7:0] ox5);
logic rst_n; assign rst_n = ~rst;
logic [3:0] x1r, x1, x1k, x1h; assign x1r = 4'(b >> e); assign x1k = x1r & ~x1h; assign x1 = |x1k ? x1k & -x1k : x1r & (~x1r + 1'b1);
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x1h <= '0; end else begin if (|x1 && v) x1h <= x1 | (x1 - 1'b1); end
logic [1:0] x1i; always_comb begin x1i = '0; unique case (1'b1) x1[0]: x1i = 0; x1[1]: x1i = 1; x1[2]: x1i = 2; x1[3]: x1i = 3; default: ; endcase end
logic [1:0][7:0] x2m [4]; logic [15:0] x2; logic [1:0] x2wa, x2ra; assign x2wa = 2'(b >> e); assign x2ra = c[31-:2]; logic [1:0] x2be; assign x2be = x1[3-:2];
always_ff @(posedge clk) begin if (v) for (int i=0;i<2;i++) if (x2be[i]) x2m[x2wa][i] <= 8'($signed(x1)); x2 <= x2m[x2ra]; end
function automatic logic [15:0] x3f(logic [15:0] s, logic [3:0] d); foreach (d[i]) s = {s[14:0], 1'b0} ^ ({16{s[15] ^ d[i]}} & 16'd44289); return s; endfunction
logic [15:0] x3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x3 <= '1; end else begin if (v) x3 <= x3f(x3, 4'(a >> e)); end
logic [255:0] x4w; logic [15:0] x4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x4w <= '0; end else begin if (v) x4w <= {x4w[239:0], 16'({4{x1}})} ; else if (1'(e >> e)) x4w[3'(x1 >> e)*16+:16] <= a; else x4w <= x4w + 256'(16'({8{x1i}})); end
assign x4 = x4w[4'($signed(v))*8+:16] ^ x4w[255-:16];
logic signed [15:0] x5i; logic signed [16:0] x5r; logic signed [7:0] x5; assign x5i = x3;
localparam logic signed [16:0] x5H = (1 <<< 7) - 1, x5L = -(1 <<< 7);
always_comb begin x5r = (x5i + $signed(17'(1) << (2-1))) >>> 2;  if (x5r > x5H) x5 = x5H[7:0]; else if (x5r < x5L) x5 = x5L[7:0]; else x5 = x5r[7:0]; end
assign ox1 = x1;
assign ox1i = x1i;
assign ox2 = x2;
assign ox3 = x3;
assign ox4 = x4;
assign ox5 = x5;
endmodule
