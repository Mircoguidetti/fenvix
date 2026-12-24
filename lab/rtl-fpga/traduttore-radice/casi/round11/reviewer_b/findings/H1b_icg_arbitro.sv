//C clk=2
// Arbitro a 32 richieste con il solito segnale `found`; il clock del registro che tiene il vincitore passa da una porta di clock accesa da `found`
module icg(input clk, input en, output gclk);
  reg q;
  always_latch if (!clk) q = en;
  assign gclk = clk & q;
endmodule
module H1b_icg_arbitro #(parameter N = 32)(input clk, input rst_n, input [N-1:0] req, input [4:0] start, output reg [4:0] winner);
  reg found; reg [4:0] idx; integer i;
  always @* begin
    found = 1'b0; idx = 5'd0;
    for (i = 0; i < N; i = i + 1)
      if (!found && req[(start + i) % N]) begin found = 1'b1; idx = (start + i) % N; end
  end
  wire gclk;
  icg u_icg(.clk(clk), .en(found), .gclk(gclk));
  always @(posedge gclk or negedge rst_n) if (!rst_n) winner <= 5'd0; else winner <= idx;
endmodule
