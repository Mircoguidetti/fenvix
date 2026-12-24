module q1(input [7:0] a, input s, output logic [7:0] y);
  logic [7:0] t [0:1];
  always @* begin
    t[0][3:0] = a[3:0]; if (s) begin t[0][7:4] = a[7:4]; y = t[0]; end
    else begin t[0][7:4] = {a[4], t[0][7:5]}; y = ~t[0]; end
    t[1] = y;
  end
endmodule
