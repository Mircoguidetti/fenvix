module skid #(parameter W=40)(input logic clk, rst_n, input logic iv, output logic ir, input logic [W-1:0] id, output logic ov, input logic ordy, output logic [W-1:0] od);
  logic [W-1:0] a, b; logic af, bf; logic afill, adrain, bfill, bdrain;
  assign afill = iv & ir; assign adrain = af & ~bf; assign bfill = adrain & ~ordy; assign bdrain = bf & ordy;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) a <= '0; else if (afill) a <= id;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) af <= 0; else if (afill | adrain) af <= afill;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) b <= '0; else if (bfill) b <= a;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) bf <= 0; else if (bfill | bdrain) bf <= bfill;
  assign ir = ~af | ~bf; assign ov = af | bf; assign od = bf ? b : a;
endmodule
