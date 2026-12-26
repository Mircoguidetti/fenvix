module F3(output [7:0] y);
  localparam A = 3;
  if (1) begin : G
    assign y = A;                                  // the enum below is not declared yet: A is 3
    typedef enum logic [2:0] {A = 7, B = 1} e;
  end
endmodule
