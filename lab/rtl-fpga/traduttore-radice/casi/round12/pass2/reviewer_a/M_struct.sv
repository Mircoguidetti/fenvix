module M_struct(input clk, input rst_n, input vi, input [7:0] d, output logic vo, output logic [7:0] q);
  typedef struct packed { logic valid; logic [7:0] data; } req_t; req_t s;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s.valid <= 0; else s.valid <= vi;
  assign s.data = d ^ 8'h55;            // campo combinatorio
  assign vo = s.valid; assign q = s.data;
endmodule
