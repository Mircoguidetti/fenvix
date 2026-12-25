//C clk=2 rst_n
interface bus2_if #(int W = 8)(input logic clk); logic valid, ready; logic [W-1:0] data; function automatic logic fire(); return valid & ready; endfunction modport m(output valid, data, input ready); modport s(input valid, data, output ready); endinterface
module snk2 #(int W = 8)(bus2_if.s b, input go, output logic [W-1:0] q, output logic h); always_ff @(posedge b.clk) begin h <= b.valid && b.ready; if (b.valid && b.ready) q <= b.data; end assign b.ready = go; endmodule
interface bus3_if #(int W = 8)(input logic clk); logic valid, ready; logic [W-1:0] data; function automatic logic fire(); return valid & ready; endfunction modport m(output valid, data, input ready); modport s(input valid, data, output ready); endinterface
module snk3 #(int W = 8)(bus3_if.s b, input go, output logic [W-1:0] q, output logic h); always_ff @(posedge b.clk) begin h <= b.valid && b.ready; if (b.valid && b.ready) q <= b.data; end assign b.ready = go; endmodule
module t(input clk, input rst_n, input vi, input [3:0] en, input [64:0] di, output [64:0] q2, output [64:0] qo, output [0:0] vo);
logic [2:0] g1, ptr1; wire [2:0] rq1 = {vi, 2'(en ^ di[3:0])};
always_comb begin logic hit; hit = 0; g1 = '0; for (int i = 0; i < 3; i++) if (rq1[i] && !hit) begin g1[i] = 1'b1; hit = 1'b1; end end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr1 <= 1; end else begin if (|g1 && en[1]) ptr1 <= {g1[1:0], g1[2]}; end
wire [64:0] w1 = di + 65'(g1); wire v1 = (|g1);
bus2_if #(65) bi2(clk); assign bi2.valid = v1; assign bi2.data = w1; logic [64:0] iq2; logic ih2; snk2 #(65) sn2(.b(bi2), .go(en[3]), .q(iq2), .h(ih2));
wire [64:0] w2 = iq2; wire v2 = ih2;
bus3_if #(65) bi3(clk); assign bi3.valid = v2; assign bi3.data = w2; logic [64:0] iq3; logic ih3; snk3 #(65) sn3(.b(bi3), .go(en[3]), .q(iq3), .h(ih3));
wire [64:0] w3 = iq3; wire v3 = ih3;
logic [64:0] r4, sk4; logic rv4, sv4; wire rdy4 = en[3];
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rv4 <= 0; sv4 <= 0; r4 <= 0; sk4 <= 0; end else begin if (rdy4 || !rv4) begin rv4 <= sv4 || (v3); r4 <= sv4 ? sk4 : w3; sv4 <= 1'b0; end else if ((v3) && !sv4) begin sv4 <= 1'b1; sk4 <= w3; end end
wire [64:0] w4 = r4; wire v4 = rv4;
logic [4:0] g5, ptr5; wire [4:0] rq5 = {v4, 4'(en ^ w4[3:0])};
always_comb begin logic hit; hit = 0; g5 = '0; for (int i = 0; i < 5; i++) if (rq5[i] && !hit) begin g5[i] = 1'b1; hit = 1'b1; end end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr5 <= 1; end else begin if (|g5 && en[1]) ptr5 <= {g5[3:0], g5[4]}; end
wire [64:0] w5 = w4 + 65'(g5); wire v5 = (|g5);
assign q2 = w2; assign qo = w5; assign vo = v5;
endmodule
