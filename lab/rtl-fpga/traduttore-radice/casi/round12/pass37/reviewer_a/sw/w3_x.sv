module w3(input logic ca,cb, input logic [7:0] a,b, output logic [7:0] y,z); logic [7:0] p,q; always_ff @(posedge ca) p<=a; always_ff @(posedge cb) q<=b; assign y = q; assign z=p^q; endmodule
