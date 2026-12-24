//clk M4a clk=2
module M4a(input clk, rst_n, input v, input [7:0] d, output [7:0] q, output o);
  typedef struct packed { logic valid; logic [7:0] data; logic par; } s_t;
  s_t s;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin s.valid <= 1'b0; s.data <= 8'd0; end else begin s.valid <= v; s.data <= d; end
  assign s.par = ^s.data;
  assign q = s.data; assign o = s.valid & s.par;
endmodule
