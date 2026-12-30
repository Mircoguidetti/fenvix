// open drain pads in modules of their own, the pull-up is on the line outside: s is 1 when nobody pulls it down (standard, Verilator and us)
module pad(inout wire s, input logic d); assign s = d ? 1'bz : 1'b0; endmodule
module F2_pad(input logic [1:0] d, output logic s);
  tri1 sda; pad u0(sda, d[0]), u1(sda, d[1]); assign s = sda;
endmodule
