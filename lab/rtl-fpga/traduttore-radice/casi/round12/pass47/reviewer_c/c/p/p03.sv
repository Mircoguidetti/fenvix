interface bus_if #(parameter W = 16) (input logic clk, input logic rst_n); logic valid, ready; logic [W-1:0] data; modport tx (output valid, data, input ready, clk, rst_n); modport rx (input valid, data, clk, rst_n, output ready); endinterface
module stage #(parameter W = 16, parameter ID = 0) (bus_if.rx i, bus_if.tx o); logic [W-1:0] r; logic v; assign i.ready = !v || o.ready; assign o.valid = v; assign o.data = r; always_ff @(posedge i.clk or negedge i.rst_n) if (!i.rst_n) begin v <= 0; r <= '0; end else if (i.ready) begin v <= i.valid; r <= i.data * W'(3) + W'(ID); end endmodule
module p03 #(parameter N = 6) (input logic clk, rst_n, input logic iv, output logic ir, input logic [15:0] d, output logic ov, input logic orr, output logic [15:0] q);
  bus_if #(16) b [N+1] (.clk, .rst_n); assign b[0].valid = iv; assign b[0].data = d; assign ir = b[0].ready; assign ov = b[N].valid; assign q = b[N].data; assign b[N].ready = orr;
  for (genvar i = 0; i < N; i++) begin : g stage #(16, i) s (.i(b[i]), .o(b[i+1])); end
endmodule
module chk (input logic clk, v, r); a: assert property (@(posedge clk) v && !r |=> v); endmodule
bind stage chk c (.clk(i.clk), .v(o.valid), .r(o.ready));
