module cdc_hs(input logic clk, clk2, rst_n, input logic v, output logic rdy, input logic [31:0] d, output logic ov, output logic [31:0] q);
  logic req, ack; logic [31:0] h; (* ASYNC_REG="TRUE" *) logic [2:0] rs, as; 
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin req <= 0; as <= 0; h <= 0; end else begin as <= {as[1:0], ack}; if (v & rdy) begin req <= ~req; h <= d; end end
  assign rdy = req == as[2];
  always_ff @(posedge clk2 or negedge rst_n) if (!rst_n) begin ack <= 0; rs <= 0; ov <= 0; q <= 0; end else begin rs <= {rs[1:0], req}; ov <= rs[2]^ack; if (rs[2]^ack) begin q <= h; ack <= rs[2]; end end
endmodule
