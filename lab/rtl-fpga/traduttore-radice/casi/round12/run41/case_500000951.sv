module case_500000951_x1 #(parameter type T = logic [7:0], parameter int D = 8, localparam int A = $clog2(D)) (input logic clk, rst, push, pop, input T d, output T q, output logic full, empty, output logic [A:0] cnt);
T m [D]; logic [A:0] w, r; assign cnt = w - r; assign full = cnt == D; assign empty = w == r; assign q = m[r[A-1:0]];
always_ff @(posedge clk) if (rst) begin w <= '0; r <= '0; end else begin if (push && !full) begin m[w[A-1:0]] <= d; w <= w + 1'b1; end if (pop && !empty) r <= r + 1'b1; end
endmodule
module case_500000951(input logic clk, rst, v, input logic [15:0] a, input logic signed [15:0] b, input logic [31:0] c, input logic [3:0] e, output logic [7:0] ox1, output logic [3:0] ox1n, output logic [7:0] ox2, output logic [15:0] ox3, output logic [8:0] ox4);
logic rst_n; assign rst_n = ~rst;
logic [7:0] x1; logic x1f, x1e; logic [3:0] x1n; case_500000951_x1 ux1 (.clk, .rst, .push(1'(b >> e)), .pop(a[2+:1]), .d(c[31-:8]), .q(x1), .full(x1f), .empty(x1e), .cnt(x1n));
logic signed [7:0] x2i; logic [7:0] x2; assign x2i = b[15-:8]; always_comb casez ({e, x2i[7]}) 5'b1???1: x2 = x2i >>> 3; 5'b????1: x2 = '0; 5'b01??0: x2 = x2i > 16 ? 16 : x2i; default: x2 = x2i; endcase
logic [255:0] x3w; logic [15:0] x3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x3w <= '0; end else begin if (v) x3w <= {x3w[239:0], b} ; else if (1'(e >> e)) x3w[x1[5+:3]*16+:16] <= 16'(e); else x3w <= x3w + 256'(16'($signed(v))); end
assign x3 = x3w[4'($signed(v))*8+:16] ^ x3w[255-:16];
logic  [3:0] x4a [3]; logic signed [3:0] x4w [3]; logic signed [8:0] x4p [1:3]; logic signed [8:0] x40; assign x40 = b[15-:9];
for (genvar i=0;i<3;i++) begin : gx4 assign x4a[i] = x3[15-:4] + 4'(i); assign x4w[i] = a[5+:4] ^ 4'(i*3); logic signed [8:0] h; if (i == 0) assign h = x40; else assign h = x4p[i];
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x4p[i+1] <= '0; end else begin if (b[15-:1]) x4p[i+1] <= h + x4a[i] * x4w[i]; end
end
logic signed [8:0] x4; assign x4 = x4p[3];
assign ox1 = x1;
assign ox1n = x1n;
assign ox2 = x2;
assign ox3 = x3;
assign ox4 = x4;
endmodule
