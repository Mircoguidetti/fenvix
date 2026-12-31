module t(input logic clk, rst, input logic [7:0] a, output logic [7:0] y);
logic [7:0] \a.b[3] , \class , __Vdly__y, y__DOT__z, int_; always_ff @(posedge clk) begin \a.b[3] <= a; __Vdly__y <= \a.b[3] ; end assign y = __Vdly__y ^ y__DOT__z ^ \class ; assign y__DOT__z = 1, \class = a, int_ = 0;
endmodule
