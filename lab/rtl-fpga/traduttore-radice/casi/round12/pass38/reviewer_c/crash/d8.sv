module d8(input logic clk, rst_n, input logic v, output logic r, input logic [15:0] d, output logic ov, input logic ordy, output logic [15:0] q, output logic [7:0] fr);
  logic [15:0] m [128]; logic [7:0] wp, rp; logic [8:0] any; logic [7:0] rq; wire full = wp[7] != rp[7] && wp[6:0] == rp[6:0]; assign r = !full; assign ov = wp != rp; assign q = m[rp[6:0]];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= 0; rp <= 0; end else begin wp <= wp + (v & r); rp <= rp + (ov & ordy); end always_ff @(posedge clk) if (v & r) m[wp[6:0]] <= d;
  assign any[0] = 0; for (genvar i=0;i<8;i++) begin assign fr[i] = wp[i] & ~any[i]; assign any[i+1] = any[i] | wp[i]; end
endmodule
