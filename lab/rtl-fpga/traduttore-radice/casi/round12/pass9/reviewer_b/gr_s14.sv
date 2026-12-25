//C clk=2,c2=6@1 rst_n
interface bus2_if #(int W = 8)(input logic clk); logic valid, ready; logic [W-1:0] data; function automatic logic fire(); return valid & ready; endfunction modport m(output valid, data, input ready); modport s(input valid, data, output ready); endinterface
module snk2 #(int W = 8)(bus2_if.s b, input go, output logic [W-1:0] q, output logic h); always_ff @(posedge b.clk) begin h <= b.valid && b.ready; if (b.valid && b.ready) q <= b.data; end assign b.ready = go; endmodule
module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [32:0] di, output [32:0] q3, output [32:0] qo, output [0:0] vo);
logic [1:0] g1, ptr1; wire [1:0] rq1 = {vi, 1'(en ^ di[3:0])};
wire [1:0] mk1 = rq1 & ~(ptr1 - 1'b1); assign g1 = |mk1 ? mk1 & -mk1 : rq1 & (~rq1 + 1'b1);
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr1 <= 1; end else begin if (|g1 && en[1]) ptr1 <= {g1[0:0], g1[1]}; end
wire [32:0] w1 = di + 33'(g1); wire v1 = (|g1);
bus2_if #(33) bi2(clk); assign bi2.valid = v1; assign bi2.data = w1; logic [32:0] iq2; logic ih2; snk2 #(33) sn2(.b(bi2), .go(en[3]), .q(iq2), .h(ih2));
wire [32:0] w2 = iq2; wire v2 = ih2;
typedef struct packed { logic last; logic [32:0] data; } pl3_t; pl3_t m3 [5]; logic [2:0] wp3, rp3; logic [3:0] c3; wire full3 = c3 == 5; wire push3 = v2 && !full3; wire pop3 = c3 != 0 && en[1]; pl3_t h3;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp3 <= 0; rp3 <= 0; c3 <= 0; end else begin if (push3) wp3 <= wp3 == 4 ? '0 : wp3 + 1'b1; if (pop3) rp3 <= rp3 == 4 ? '0 : rp3 + 1'b1; case ({push3, pop3}) 2'b10: c3 <= c3 + 1; 2'b01: c3 <= c3 - 1; default: ; endcase end
always_ff @(posedge clk) if (push3) m3[wp3] <= '{last: ^w2, data: w2};
assign h3 = m3[rp3];
wire [32:0] w3 = h3.data ^ {33{h3.last}}; wire v3 = pop3;
assign q3 = w3; assign qo = w3; assign vo = v3;
endmodule
