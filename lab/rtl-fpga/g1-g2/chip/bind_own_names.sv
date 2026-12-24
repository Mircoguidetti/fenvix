// Round 31: names declared in the module that are not signals: enum literals (also from a range and from an enum
// without a type name), a type, a `let` and a function. A bench bind that uses one must stop the wrapper.
module bon(input logic clk, input logic [7:0] d, output logic [7:0] q);
  typedef enum logic [2:0] {S1 = 3'd1, S2 = 3'd2} s_t;
  typedef enum logic [2:0] {R[2:4]} r_t;
  enum logic [1:0] {X0, X1} xs;
  typedef logic [4:0] w_t;
  let next_d = d + 8'd1;
  function automatic logic [7:0] f(input logic [7:0] a); return a + 8'd2; endfunction
  if (1) begin : g
    logic [7:0] w;
    always @(posedge clk) w <= d;
  end
  always @(posedge clk) xs <= X1;
  initial q = 8'd0;
  always @(posedge clk) q <= q + d;
endmodule
