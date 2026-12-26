//C clk=4,phi2=4@1 rst_n
module r1(input clk, phi2, rst_n, input [7:0] bus, input wr, output logic [7:0] cfg, output logic [3:0] n);
  logic wr_l;                                   // write strobe held by a latch open on the second phase
  always_latch if (phi2) wr_l = wr;
  always_ff @(posedge clk iff wr_l or negedge rst_n)
    if (!rst_n) begin cfg <= 8'h00; n <= '0; end else begin cfg <= bus; n <= n + 4'd1; end
endmodule
