// round 34 (HIGH, three reviewers, and MEDIUM): what the outputs do at time 0. o0 to o2 are there before the first
// `initial` of the bench (a tie-off, through a cell, through an always_comb), o3 has its value from its declaration and
// the same one again from an `initial`, o4 has an `initial` that does not run; the others change at time 0, behind an
// assign, an always_comb, a cell, two wires, or from one value to another (o9)
module tmz_pass(input [3:0] a, output [3:0] y); assign y = a; endmodule
module tmz_count(input clk, input [3:0] a, output reg [3:0] y);
  initial y = 4'd12;
  always @(posedge clk) y <= y + a;
endmodule
module tmz(input clk, input [3:0] d, output [3:0] o0, o1, output logic [3:0] o2, output [3:0] o3, o4, o5,
           output logic [3:0] o6, output [3:0] o7, o8, o9, o10);
  wire [3:0] two = 4'd2;
  reg [3:0] r3 = 4'd3, r4 = 4'd4, r9 = 4'd1;
  reg [3:0] r5, r6, r7, r8;
  wire [3:0] w8 = r8;
  assign o0 = 4'd7;
  tmz_pass p1(.a(4'd1), .y(o1));
  always_comb o2 = two;
  initial r3 = 4'd3;
  initial if (two == 4'd3) r4 = 4'd9;
  initial begin r5 = 4'd5; r6 = 4'd6; r7 = 4'd7; r8 = 4'd8; r9 = 4'd9; end
  assign o3 = r3, o4 = r4, o5 = r5, o8 = w8, o9 = r9;
  always_comb o6 = r6;
  tmz_pass p7(.a(r7), .y(o7));
  tmz_count c10(.clk(clk), .a(d), .y(o10));
  always @(posedge clk) begin
    r3 <= r3 + d; r4 <= r4 + d; r5 <= r5 + d; r6 <= r6 + d; r7 <= r7 + d; r8 <= r8 + d; r9 <= r9 + d;
  end
endmodule
