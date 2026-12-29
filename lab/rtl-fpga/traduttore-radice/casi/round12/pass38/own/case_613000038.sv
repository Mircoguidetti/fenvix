//C clk=2
module case_613000038(input logic clk, rst_n, en, input logic [1:0] x, z, input logic [3:0] v, input logic [2:0] s, output logic [1:0] y0, output logic [1:0] y1, output logic [1:0] y2);
logic [1:0] m0 [0:7]; assign m0[0] = x;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin m0[3] <= 0; end else if (s[0]) begin m0[{1'b1, s[1:0]}] <= z; end
logic [1:0] o2 [0:3]; for (genvar i=0;i<2;i++) begin if (i == 0) assign o2[0] = x; else assign o2[2*i] = (o2[2*i-1] > z ? o2[2*i-1] : z); always_ff @(negedge clk) begin o2[2*i+1] <= o2[2*i] + 1; end end
struct packed {logic valid; logic [1:0] data; logic [3:0] id; logic par;} t3; assign t3.par = t3.valid & en;
always_ff @(negedge clk or negedge rst_n) if (!rst_n) begin t3.valid <= 0; t3.data <= '0; end else if (en) begin t3.valid <= v[0]; t3.data <= x - t3.data; end
assign t3.id = v ^ t3.valid;
assign y0 = m0[s];
assign y1 = o2[s%4];
assign y2 = 2'(t3);
endmodule
