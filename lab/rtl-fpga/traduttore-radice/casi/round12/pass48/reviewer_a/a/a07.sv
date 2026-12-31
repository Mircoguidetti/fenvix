module icg(input logic clk, en, te, output logic g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module t(input logic clk, rst_n, en, te, se, si, input logic [15:0] d, output logic [15:0] q, output logic [15:0] s, output logic so);
  logic g; logic [15:0] r, a; icg u(.clk, .en, .te(te | se), .g);
  always_ff @(posedge g or negedge rst_n) if (!rst_n) r <= '0; else if (se) r <= {r[14:0], si}; else r <= d;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) a <= '0; else if (se) a <= {a[14:0], r[15]}; else a <= a + r;
  assign so = a[15]; assign q = r; assign s = a;
endmodule
