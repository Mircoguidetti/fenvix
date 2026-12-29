module r3(input clk, input rst_n, input v, input signed [7:0] a, w, output logic signed [23:0] s, output logic [3:0] n, output logic ov);
 // a reset released on the clock (two registers), as in every chip, and a multiply-add unit behind it
 logic s1, rs_n; logic signed [15:0] p; logic v1;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {rs_n, s1} <= 2'b00; else {rs_n, s1} <= {s1, 1'b1};
 always_ff @(posedge clk or negedge rs_n) if (!rs_n) begin p <= 0; v1 <= 0; s <= 0; n <= 0; ov <= 0; end
  else begin v1 <= v; if (v) p <= a * w; if (v1) begin s <= s + p; n <= n + 1; end ov <= v1 && n == 15; end
endmodule
