//C clk=2
module case_612000048(input logic clk, rst_n, en, input logic [0:0] x, z, input logic [3:0] v, input logic [2:0] s, output logic [0:0] y0, output logic [0:0] y1);
logic [8:0] b0; assign b0[1:0] = 2'({x, v, z});
always_ff @(posedge clk) if (!rst_n) begin b0[8 -: 6] <= '0; end else begin b0[8 -: 6] <= b0 >> 1; end
struct packed {logic valid; logic [0:0] data; logic [3:0] id; logic par;} t2; assign t2.par = ^x;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin t2.valid <= 0; t2.data <= '0; end else begin t2.valid <= t2.par; t2.data <= (x > t2.data ? x : t2.data); end
always_latch if (en) t2.id = v;
assign y0 = 1'(b0[s]);
assign y1 = 1'(t2.id) + t2.valid;
endmodule
