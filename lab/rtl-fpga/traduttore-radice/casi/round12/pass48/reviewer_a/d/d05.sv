module t #(W=512, B=W/8)(input logic clk, rst, input logic v, l, input logic [W-1:0] d, input logic [B-1:0] k, input logic [5:0] sk, output logic ov, ol, output logic [W-1:0] q, output logic [B-1:0] qk, output logic [6:0] n);
 // realigner: takes sk bytes away from the first beat of a packet
 logic [W-1:0] h; logic [B-1:0] hk; logic f, hv, dr; logic [2*W-1:0] c; logic [2*B-1:0] ck; assign c = {d, h} >> {sk, 3'b0}; assign ck = {k & {B{v}}, hk} >> sk;
 always_ff @(posedge clk) if (rst) begin hv <= 0; ov <= 0; ol <= 0; dr <= 0; hk <= 0; end else begin ov <= 0; ol <= 0;
   if (dr) begin q <= W'({{W{1'b0}}, h} >> {sk, 3'b0}); qk <= hk >> sk; ov <= |(hk >> sk); ol <= 1; dr <= 0; hv <= 0; hk <= 0; end
   else if (v) begin h <= d; hk <= k; hv <= 1; if (hv) begin q <= c[W-1:0]; qk <= ck[B-1:0]; ov <= 1; end dr <= l; end end
 always_comb begin n = 0; for (int i = 0; i < B; i++) begin if (!qk[i]) break; n++; end end
endmodule
