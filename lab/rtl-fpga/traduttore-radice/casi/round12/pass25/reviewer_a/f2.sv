module f2(input signed [1:0][7:0] v, output [23:0] y, z, output lt); 
  assign y = v[1:0];        // all the elements: unsigned for the standard (11.8.1)
  assign z = {v[1:0]};
  assign lt = v[1:0] < 0;
endmodule
