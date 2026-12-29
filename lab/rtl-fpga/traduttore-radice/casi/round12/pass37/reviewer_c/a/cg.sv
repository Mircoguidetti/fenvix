module icg(input logic clk, en, te, output logic gclk); logic l; always_latch if (!clk) l = en | te; assign gclk = clk & l; endmodule
module rst_sync(input logic clk, rst_n, scan_mode, output logic rst_o); logic [1:0] s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= 0; else s <= {s[0],1'b1}; assign rst_o = scan_mode ? rst_n : s[1]; endmodule
module cgtop(input logic clk, rst_n, te, scan_en, si, input logic [3:0] en, input logic [3:0][7:0] d, output logic [3:0][7:0] q, output logic so);
  logic r; rst_sync rs(.clk, .rst_n, .scan_mode(te), .rst_o(r));
  logic [4:0] sc; assign sc[0]=si; assign so=sc[4];
  for (genvar i=0;i<4;i++) begin : l
    logic g; icg c(.clk, .en(en[i]), .te, .gclk(g));
    always_ff @(posedge g or negedge r) if (!r) q[i] <= 8'(i); else if (scan_en) q[i] <= {q[i][6:0], sc[i]}; else q[i] <= d[i] + q[(i+1)%4];
    assign sc[i+1] = q[i][7];
  end
endmodule
