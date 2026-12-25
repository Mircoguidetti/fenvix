//C clk=2 rst_n
interface bus3_if #(int W = 8)(input logic clk); logic valid, ready; logic [W-1:0] data; function automatic logic fire(); return valid & ready; endfunction modport m(output valid, data, input ready); modport s(input valid, data, output ready); endinterface
module snk3 #(int W = 8)(bus3_if.s b, input go, output logic [W-1:0] q, output logic h); always_ff @(posedge b.clk) begin h <= b.valid && b.ready; if (b.valid && b.ready) q <= b.data; end assign b.ready = go; endmodule
interface bus4_if #(int W = 8)(input logic clk); logic valid, ready; logic [W-1:0] data; function automatic logic fire(); return valid & ready; endfunction modport m(output valid, data, input ready); modport s(input valid, data, output ready); endinterface
module snk4 #(int W = 8)(bus4_if.s b, input go, output logic [W-1:0] q, output logic h); always_ff @(posedge b.clk) begin h <= b.valid && b.ready; if (b.valid && b.ready) q <= b.data; end assign b.ready = go; endmodule
module t(input clk, input rst_n, input vi, input [3:0] en, input [71:0] di, output [71:0] q2, output [71:0] q3, output [71:0] qo, output [0:0] vo);
logic [71:0] y1, p1; logic [72:0] sum1; logic z1, ov1, lt1; assign sum1 = {1'b0, di} - {1'b0, p1};
always_comb begin ov1 = (di[71] ^ p1[71]) & (sum1[71] ^ di[71]); lt1 = sum1[72] ^ ov1; unique case (en[2:0]) 3'd0: y1 = sum1[71:0]; 3'd1: y1 = di & p1; 3'd2: y1 = 72'($signed(di) >>> p1[2:0]); 3'd3: y1 = 72'(lt1); 3'd4: y1 = 72'($signed(di) < $signed(p1)); 3'd5: y1 = di << p1[3:0]; 3'd6: y1 = 72'($countones(di)); default: y1 = ~di; endcase z1 = y1 == '0; end
always_ff @(posedge clk) p1 <= di;
wire [71:0] w1 = y1; wire v1 = (z1 ^ lt1);
logic [143:0] ac2; logic [71:0] mc2; logic [6:0] ct2; wire [72:0] ps2 = ac2[143:72] + (ac2[0] ? mc2 : '0);
always_ff @(posedge clk) if (!rst_n) begin ac2 <= 0; mc2 <= 0; ct2 <= 0; end else begin if (ct2 == 0) begin if (v1) begin ct2 <= 72; ac2 <= {72'(0), w1}; mc2 <= w1; end end else begin ct2 <= ct2 - 1; ac2 <= {ps2, ac2[71:1]}; end end
wire [71:0] w2 = ac2[71:0]; wire v2 = (ct2 == 1);
bus3_if #(72) bi3(clk); assign bi3.valid = v2; assign bi3.data = w2; logic [71:0] iq3; logic ih3; snk3 #(72) sn3(.b(bi3), .go(en[3]), .q(iq3), .h(ih3));
wire [71:0] w3 = iq3; wire v3 = ih3;
bus4_if #(72) bi4(clk); assign bi4.valid = v3; assign bi4.data = w3; logic [71:0] iq4; logic ih4; snk4 #(72) sn4(.b(bi4), .go(en[3]), .q(iq4), .h(ih4));
wire [71:0] w4 = iq4; wire v4 = ih4;
logic [71:0] pd5 [0:1]; logic [1:0] pv5;
always_ff @(posedge clk) begin pd5[0] <= w4; for (int i = 1; i < 2; i++) pd5[i] <= pd5[i-1] + 72'(i); pv5 <= {pv5[0:0], v4}; end
wire [71:0] w5 = pd5[1]; wire v5 = pv5[1];
assign q2 = w2; assign q3 = w3; assign qo = w5; assign vo = v5;
endmodule
