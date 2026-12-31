//C clk=2
module e01(input clk, input [3:0] \class , \int , this_, input register_, double, input [3:0] evl, name, contextp, output logic [3:0] final_, rootq, output [3:0] trace, new_, output logic [3:0] \a.b , \a[0] , \a[1] , \x$y , \x__DOT__y , vlS_, output logic [3:0] vlF);
 logic [3:0] \a__DOT__b ; logic [3:0] x__02Ey, __Vdly__q, q, __Vcellinp; always_ff @(posedge clk) begin \a.b <= \class + \int ; \a[0] <= \a[1] ; \a[1] <= {4{double}} ^ evl; final_ <= name; rootq <= contextp & this_; q <= q + 1; __Vdly__q <= q ^ __Vdly__q; \a__DOT__b <= \a.b ; end
 assign trace = q, new_ = __Vdly__q; assign \x$y = \a__DOT__b ; always_comb \x__DOT__y = \x$y + 1; assign vlS_ = vlF; always_ff @(negedge clk) vlF <= register_ ? evl : final_; 
endmodule
