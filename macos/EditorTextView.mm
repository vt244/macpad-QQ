// SPDX-License-Identifier: GPL-3.0-only
#import "EditorTextView.h"

#include <algorithm>
#include <cmath>
#include <utility>

@interface EditorScrollContent : SCIContentView
@property(nonatomic, weak) EditorTextView *editor;
@end

@implementation EditorScrollContent
{
	NSPoint _scrollRemainder;
}

- (void)scrollWheel:(NSEvent *)event
{
	const NSEventPhase phase = event.phase;
	const NSEventPhase momentum = event.momentumPhase;
	if (momentum == NSEventPhaseNone && (!event.hasPreciseScrollingDeltas || phase == NSEventPhaseNone))
	{
		_scrollRemainder = NSZeroPoint;
		[super scrollWheel:event];
		return;
	}

	if (phase & (NSEventPhaseBegan | NSEventPhaseMayBegin | NSEventPhaseCancelled))
		_scrollRemainder = NSZeroPoint;
	EditorTextView *editor = self.editor;
	const auto lineHeight = [editor message:SCI_TEXTHEIGHT wParam:0];
	if (lineHeight <= 0)
		return;

	CGFloat dx = -event.scrollingDeltaX;
	CGFloat dy = -event.scrollingDeltaY;
	if (!dx && (event.modifierFlags & NSEventModifierFlagShift))
		std::swap(dx, dy);

	// Scintilla scrolls in whole display lines. Keep sub-line movement across
	// the gesture and its momentum events so the decaying deltas still scroll.
	_scrollRemainder.y += dy;
	const auto lines = static_cast<sptr_t>(std::trunc(_scrollRemainder.y / lineHeight));
	_scrollRemainder.y -= lines * lineHeight;
	if (lines)
		[editor message:SCI_LINESCROLL wParam:0 lParam:lines];

	if ([editor message:SCI_GETWRAPMODE] == SC_WRAP_NONE)
	{
		_scrollRemainder.x += dx;
		const auto pixels = static_cast<sptr_t>(std::trunc(_scrollRemainder.x));
		_scrollRemainder.x -= pixels;
		if (pixels)
		{
			const auto offset = [editor message:SCI_GETXOFFSET];
			[editor message:SCI_SETXOFFSET wParam:std::max<sptr_t>(0, offset + pixels)];
		}
	}
	if (momentum & (NSEventPhaseEnded | NSEventPhaseCancelled))
		_scrollRemainder = NSZeroPoint;
}
@end

@implementation EditorTextView
+ (Class)contentViewClass
{
	return EditorScrollContent.class;
}

- (instancetype)initWithFrame:(NSRect)frame
{
	if ((self = [super initWithFrame:frame]))
		((EditorScrollContent *)self.content).editor = self;
	return self;
}
@end
