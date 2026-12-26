//C clk=2,slow=6@1
module j7(input clk, slow, req, input [7:0] d, output logic [7:0] hits, q);
  logic seen; always_latch if (!req) seen = slow;        // phase of the slow clock, held while the request is high
  wire hit = req & seen;
  always_ff @(posedge hit) hits <= hits + 8'd1;
  always_ff @(posedge clk) q <= d;
endmodule
