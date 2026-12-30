// DDR data path: clock used as data, both edges, strobe delayed by half a cycle, serialiser 8:1 with a divided clock
module w02 #(parameter W = 16) (input logic ck, rst_n, input logic [W-1:0] dr, df, input logic [8*W-1:0] pd, output logic [W-1:0] dq, output logic dqs, output logic [2*W-1:0] rx, output logic [W-1:0] ser, output logic wck);
  logic [W-1:0] r, f, fn; logic [1:0] c; logic [3:0][2*W-1:0] sh; logic oe;
  always_ff @(posedge ck or negedge rst_n) if (!rst_n) begin r <= '0; f <= '0; oe <= 0; end else begin r <= dr; f <= df; oe <= 1; end
  always_ff @(negedge ck) fn <= f; assign dq = ck ? r : fn, dqs = ck & oe;
  logic [W-1:0] a, b; always_ff @(posedge dqs) a <= dr ^ df; always_ff @(negedge dqs) b <= dq; always_ff @(posedge ck) rx <= {b, a};
  always_ff @(posedge ck or negedge rst_n) if (!rst_n) c <= 0; else c <= c + 1; assign wck = c[1];
  always_ff @(posedge ck) if (c == 0) sh <= pd; else sh <= {32'd0, sh[3:1]}; assign ser = ck ? sh[0][W-1:0] : sh[0][2*W-1:W];
endmodule
