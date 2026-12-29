module regf(input logic clk, input logic [4:0] ra1, ra2, wa, input logic we, input logic [31:0] wd, input logic [31:0] imm, input logic [2:0] f3, input logic alt, use_imm, output logic [31:0] res, output logic zero, lt);
  logic [31:0] x [31:0];
  logic [31:0] a, b, a_q, b_q; logic [2:0] f3_q; logic alt_q;
  always_ff @(posedge clk) if (we && wa != 0) x[wa] <= wd;
  assign a = ra1 == 0 ? '0 : (we && wa == ra1) ? wd : x[ra1];
  assign b = use_imm ? imm : ra2 == 0 ? '0 : (we && wa == ra2) ? wd : x[ra2];
  always_ff @(posedge clk) begin a_q <= a; b_q <= b; f3_q <= f3; alt_q <= alt; end
  always_comb begin
    unique case (f3_q)
      3'd0: res = alt_q ? a_q - b_q : a_q + b_q;
      3'd1: res = a_q << b_q[4:0];
      3'd2: res = {31'b0, $signed(a_q) < $signed(b_q)};
      3'd3: res = {31'b0, a_q < b_q};
      3'd4: res = a_q ^ b_q;
      3'd5: res = alt_q ? $unsigned($signed(a_q) >>> b_q[4:0]) : a_q >> b_q[4:0];
      3'd6: res = a_q | b_q;
      default: res = a_q & b_q;
    endcase
  end
  assign zero = ~|res; assign lt = $signed(a_q) < 0;
endmodule
