// U5b: the UVM bench of the G3 cases. One agent for any chip: the inputs are one vector and the outputs another one (g3_if), and
// cases.py writes the module that connects each chip and the class of each test. What the monitors see is printed, and
// prova_g3_uvm.py compares the lines of the chip with the ones of the wrapper.
interface g3_if;
  logic clk = 0;
  logic [255:0] in = 0;
  wire [511:0] out;
  bit run = 0, do_force = 0, do_release = 0;
  int changes [16];
  always #5 if (run) clk = !clk;
endinterface

package g3_pkg;
  import uvm_pkg::*;

  // when the inputs change. AFTER: with `=`, 1 and 3 units after the rising edge and 1 after the falling one; NBA: with `<=` at
  // the edge; INSTANT: twice in the same instant; FREE: every 4 and 6 units, also at the falling edge and while the clock is low or high (never at the rising edge: limit 1); NO_EDGE: the clock stands still
  // for 20 changes; RACE: with `=` at the edge itself (limit 1); ZERO_DELAY: with `=` after a `#0` (limit 8)
  typedef enum {AFTER, NBA, INSTANT, FREE, NO_EDGE, RACE, ZERO_DELAY} style_t;

  class g3_config extends uvm_object;
    `uvm_object_utils(g3_config)
    virtual g3_if vif;
    style_t style = AFTER;
    int items = 60, wait_bit = -1, force_at = -1, force_time = 0;
    bit [255:0] rare = 0, rare_n = 0;             // inputs mostly at 0, mostly at 1 (resets): the other value in the first two items
    bit two_monitors = 0;
    function new(string name = "g3_config"); super.new(name); endfunction
  endclass

  class g3_item extends uvm_sequence_item;
    bit [255:0] value;
    `uvm_object_utils(g3_item)
    function new(string name = "g3_item"); super.new(name); endfunction
  endclass

  // the same values in every simulator and build: no randomize()
  class g3_sequence extends uvm_sequence #(g3_item);
    `uvm_object_utils(g3_sequence)
    g3_config cfg;
    bit [63:0] state = 64'h9e3779b97f4a7c15;
    function new(string name = "g3_sequence"); super.new(name); endfunction
    function bit [63:0] next();
      state ^= state << 13; state ^= state >> 7; state ^= state << 17;
      return state;
    endfunction
    task body();
      for (int n = 0; n < cfg.items; n++) begin
        bit few;
        req = g3_item::type_id::create("req");
        start_item(req);
        req.value = {next(), next(), next(), next()};
        few = n < 2 || (next() & 31) == 0;
        req.value = (req.value & ~cfg.rare) | (few ? cfg.rare : 0);
        req.value = (req.value | cfg.rare_n) & ~(few ? cfg.rare_n : 0);
        finish_item(req);
      end
    endtask
  endclass

  class g3_driver extends uvm_driver #(g3_item);
    `uvm_component_utils(g3_driver)
    g3_config cfg;
    int n = 0;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase);
      if (!uvm_config_db#(g3_config)::get(this, "", "cfg", cfg)) `uvm_fatal("G3", "no configuration")
    endfunction
    task run_phase(uvm_phase phase);
      cfg.vif.run = cfg.style != NO_EDGE;
      forever begin
        seq_item_port.get_next_item(req);
        case (cfg.style)
          AFTER: case (n % 3)
            0: begin @(posedge cfg.vif.clk); #1 cfg.vif.in = req.value; end
            1: #2 cfg.vif.in = req.value;
            2: begin @(negedge cfg.vif.clk); #1 cfg.vif.in = req.value; end
          endcase
          NBA: begin @(posedge cfg.vif.clk); cfg.vif.in <= req.value; end
          INSTANT: begin
            if (n % 2 == 0) @(posedge cfg.vif.clk); else @(negedge cfg.vif.clk);
            #1 cfg.vif.in = req.value;
            #1 cfg.vif.in = ~req.value;
            #0 cfg.vif.in = req.value ^ (req.value >> 1);
          end
          FREE: if (n % 2 == 0) #4 cfg.vif.in = req.value; else #6 cfg.vif.in = req.value;
          NO_EDGE: begin
            #3 cfg.vif.in = req.value;
            if (n >= 20) begin #1 cfg.vif.clk = !cfg.vif.clk; end
          end
          RACE: begin @(posedge cfg.vif.clk); cfg.vif.in = req.value; end
          ZERO_DELAY: begin @(negedge cfg.vif.clk); #1 cfg.vif.in = ~req.value; #0 cfg.vif.in = req.value; end
        endcase
        n++;
        seq_item_port.item_done();
      end
    endtask
  endclass

  // prints the outputs at the rising edge (before the update), 4 units later, at the falling edge and 4 units later
  class g3_monitor extends uvm_monitor;
    `uvm_component_utils(g3_monitor)
    g3_config cfg;
    uvm_analysis_port #(g3_item) ap;
    function new(string name, uvm_component parent); super.new(name, parent); ap = new("ap", this); endfunction
    function void build_phase(uvm_phase phase);
      if (!uvm_config_db#(g3_config)::get(this, "", "cfg", cfg)) `uvm_fatal("G3", "no configuration")
    endfunction
    function void see(string what);
      g3_item t = g3_item::type_id::create("t");
      $display("G3 %s %0t %s %h", get_name(), $time, what, cfg.vif.out);
      t.value = cfg.vif.out[255:0];
      ap.write(t);
    endfunction
    task run_phase(uvm_phase phase);
      if (cfg.style == NO_EDGE) forever #2 see("still");
      else forever begin
        @(posedge cfg.vif.clk); see("up");
        #4 see("high");
        @(negedge cfg.vif.clk); see("down");
        #4 see("low");
      end
    endtask
  endclass

  // waits for the outputs, not for the clock
  class g3_waiter extends uvm_component;
    `uvm_component_utils(g3_waiter)
    g3_config cfg;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase);
      if (!uvm_config_db#(g3_config)::get(this, "", "cfg", cfg)) `uvm_fatal("G3", "no configuration")
    endfunction
    task run_phase(uvm_phase phase);
      fork
        begin #1 $display("G3 zero changes %p out %h", cfg.vif.changes, cfg.vif.out); end
        if (cfg.wait_bit >= 0) forever begin
          @(posedge cfg.vif.out[cfg.wait_bit]); $display("G3 wait %0t up", $time);
          wait (!cfg.vif.out[cfg.wait_bit]); $display("G3 wait %0t down", $time);
        end
        if (cfg.force_at >= 0) begin
          #(cfg.force_at) cfg.vif.do_force = 1;
          if (cfg.force_time > 0) begin #(cfg.force_time) cfg.vif.do_release = 1; end
        end
      join
    endtask
    function void report_phase(uvm_phase phase);
      $display("G3 end changes %p", cfg.vif.changes);
    endfunction
  endclass

  // counts the samples and the ones that differ from the sample before: a chip that does nothing proves nothing
  class g3_scoreboard extends uvm_subscriber #(g3_item);
    `uvm_component_utils(g3_scoreboard)
    int samples = 0, moves = 0;
    bit [255:0] last;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void write(g3_item t);
      if (samples > 0 && t.value != last) moves++;
      samples++; last = t.value;
    endfunction
    function void check_phase(uvm_phase phase);
      if (samples == 0 || moves == 0) `uvm_error("G3", $sformatf("%0d samples, %0d changes: the test proves nothing", samples, moves))
      else $display("G3 samples %0d", samples);
    endfunction
  endclass

  class g3_env extends uvm_env;
    `uvm_component_utils(g3_env)
    g3_config cfg;
    g3_driver driver; uvm_sequencer #(g3_item) sequencer; g3_monitor monitor, monitor_2; g3_waiter waiter; g3_scoreboard scoreboard;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase);
      if (!uvm_config_db#(g3_config)::get(this, "", "cfg", cfg)) `uvm_fatal("G3", "no configuration")
      driver = g3_driver::type_id::create("driver", this);
      sequencer = uvm_sequencer#(g3_item)::type_id::create("sequencer", this);
      monitor = g3_monitor::type_id::create("monitor", this);
      if (cfg.two_monitors) monitor_2 = g3_monitor::type_id::create("monitor_2", this);
      waiter = g3_waiter::type_id::create("waiter", this);
      scoreboard = g3_scoreboard::type_id::create("scoreboard", this);
    endfunction
    function void connect_phase(uvm_phase phase);
      driver.seq_item_port.connect(sequencer.seq_item_export);
      monitor.ap.connect(scoreboard.analysis_export);
    endfunction
  endclass

  class g3_test extends uvm_test;
    g3_config cfg; g3_env env;
    string chip;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual function void configure(); endfunction
    function void build_phase(uvm_phase phase);
      cfg = g3_config::type_id::create("cfg");
      configure();
      if (!uvm_config_db#(virtual g3_if)::get(null, "", chip, cfg.vif)) `uvm_fatal("G3", {"no chip ", chip, " in this build"})
      uvm_config_db#(g3_config)::set(this, "*", "cfg", cfg);
      env = g3_env::type_id::create("env", this);
    endfunction
    task run_phase(uvm_phase phase);
      g3_sequence s = g3_sequence::type_id::create("s");
      phase.raise_objection(this);
      s.cfg = cfg;
      s.start(env.sequencer);
      #20 phase.drop_objection(this);
    endtask
  endclass
endpackage
