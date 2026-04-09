/**
 * FIFO Assertions and Coverage Module
 * Verifies critical FIFO protocol, pointer, and occupancy behavior
 */

module fifo_assertions (
  input logic       clk,
  input logic       rst,
  input logic       wr,
  input logic       rd,
  input logic [7:0] datain,
  input logic [7:0] dataout,
  input logic       empty,
  input logic       full,
  input logic [3:0] counter,
  input logic [2:0] rdptr,
  input logic [2:0] wdptr
);

  localparam int DEPTH = (1 << ($bits(counter) - 1));

  logic wr_accept;
  logic rd_accept;

  always_comb begin
    wr_accept = wr && !full;
    rd_accept = rd && !empty;
  end

  // ==========================================
  // Status/Counter Assertions
  // ==========================================

  property p_empty_definition;
    @(posedge clk) disable iff (rst)
    empty == (counter == 0);
  endproperty
  assert property (p_empty_definition)
    else $error("ASSERTION FAILED: empty flag inconsistent with counter=%0d", counter);

  property p_full_definition;
    @(posedge clk) disable iff (rst)
    full == (counter == DEPTH);
  endproperty
  assert property (p_full_definition)
    else $error("ASSERTION FAILED: full flag inconsistent with counter=%0d", counter);

  property p_counter_bounds;
    @(posedge clk) disable iff (rst)
    counter <= DEPTH;
  endproperty
  assert property (p_counter_bounds)
    else $error("ASSERTION FAILED: counter out of range counter=%0d", counter);

  property p_counter_inc_on_write_only;
    @(posedge clk) disable iff (rst)
    (wr_accept && !rd_accept) |=> counter == ($past(counter) + 1);
  endproperty
  assert property (p_counter_inc_on_write_only)
    else $error("ASSERTION FAILED: counter did not increment on write-only accepted cycle");

  property p_counter_dec_on_read_only;
    @(posedge clk) disable iff (rst)
    (rd_accept && !wr_accept) |=> counter == ($past(counter) - 1);
  endproperty
  assert property (p_counter_dec_on_read_only)
    else $error("ASSERTION FAILED: counter did not decrement on read-only accepted cycle");

  property p_counter_stable_on_simul;
    @(posedge clk) disable iff (rst)
    (wr_accept && rd_accept) |=> counter == $past(counter);
  endproperty
  assert property (p_counter_stable_on_simul)
    else $error("ASSERTION FAILED: counter changed on simultaneous accepted read/write");

  property p_counter_stable_on_blocked_ops;
    @(posedge clk) disable iff (rst)
    ((wr && full && !rd_accept) || (rd && empty && !wr_accept)) |=> counter == $past(counter);
  endproperty
  assert property (p_counter_stable_on_blocked_ops)
    else $error("ASSERTION FAILED: counter changed during blocked overflow/underflow attempt");

  // ==========================================
  // Pointer Assertions
  // ==========================================

  property p_wdptr_advances_when_write_accepted;
    @(posedge clk) disable iff (rst)
    wr_accept |=> wdptr == ($past(wdptr) + 1'b1);
  endproperty
  assert property (p_wdptr_advances_when_write_accepted)
    else $error("ASSERTION FAILED: wdptr did not advance on accepted write");

  property p_wdptr_stable_when_write_not_accepted;
    @(posedge clk) disable iff (rst)
    !wr_accept |=> wdptr == $past(wdptr);
  endproperty
  assert property (p_wdptr_stable_when_write_not_accepted)
    else $error("ASSERTION FAILED: wdptr changed without accepted write");

  property p_rdptr_advances_when_read_accepted;
    @(posedge clk) disable iff (rst)
    rd_accept |=> rdptr == ($past(rdptr) + 1'b1);
  endproperty
  assert property (p_rdptr_advances_when_read_accepted)
    else $error("ASSERTION FAILED: rdptr did not advance on accepted read");

  property p_rdptr_stable_when_read_not_accepted;
    @(posedge clk) disable iff (rst)
    !rd_accept |=> rdptr == $past(rdptr);
  endproperty
  assert property (p_rdptr_stable_when_read_not_accepted)
    else $error("ASSERTION FAILED: rdptr changed without accepted read");

  // ==========================================
  // Reset Assertions
  // ==========================================

  property p_reset_state;
    @(posedge clk)
    rst |-> (counter == 0 && rdptr == 0 && wdptr == 0 && empty && !full);
  endproperty
  assert property (p_reset_state)
    else $error("ASSERTION FAILED: FIFO reset state is incorrect");

  // ==========================================
  // Coverage Goals
  // ==========================================

  covergroup cg_fifo_ops @(posedge clk);
    cp_ops: coverpoint {wr, rd, full, empty} {
      bins idle                 = {4'b0000};
      bins write_only           = {4'b1000};
      bins read_only            = {4'b0100};
      bins simultaneous         = {4'b1100};
      bins write_when_full      = {4'b1010};
      bins read_when_empty      = {4'b0101};
      bins wr_rd_when_full      = {4'b1110};
      bins wr_rd_when_empty     = {4'b1101};
    }

    cp_counter: coverpoint counter {
      bins empty_bin  = {0};
      bins low_bin    = {[1:(DEPTH/2)-1]};
      bins mid_bin    = {DEPTH/2};
      bins high_bin   = {[(DEPTH/2)+1:DEPTH-1]};
      bins full_bin   = {DEPTH};
    }

    cp_rdptr: coverpoint rdptr {
      bins all_ptrs[] = {[0:DEPTH-1]};
    }

    cp_wdptr: coverpoint wdptr {
      bins all_ptrs[] = {[0:DEPTH-1]};
    }

    cross_ops_counter: cross cp_ops, cp_counter;
  endgroup

  covergroup cg_fifo_transitions @(posedge clk);
    cp_empty_to_full: coverpoint counter {
      bins empty_to_full = (0 => 1 => 2 => 3 => 4 => 5 => 6 => 7 => DEPTH);
    }

    cp_full_to_empty: coverpoint counter {
      bins full_to_empty = (DEPTH => 7 => 6 => 5 => 4 => 3 => 2 => 1 => 0);
    }
  endgroup

  cg_fifo_ops         cg_fifo_ops_inst = new();
  cg_fifo_transitions cg_fifo_trn_inst = new();

  cover property (@(posedge clk) disable iff (rst) empty ##[1:32] full);
  cover property (@(posedge clk) disable iff (rst) full ##[1:32] empty);

endmodule

bind fifo_m fifo_assertions u_fifo_assertions (.*);
