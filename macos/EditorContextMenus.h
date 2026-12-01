// SPDX-License-Identifier: GPL-3.0-only
#import <Cocoa/Cocoa.h>
#import "EditorTextView.h"

@class EditorDocument;

NSMenu *EditorTabMenu(EditorDocument *document);
void EditorRunTabCommand(EditorDocument *document, NSInteger command);
BOOL EditorCanRunTabCommand(EditorDocument *document, NSInteger command);
NSColor *EditorTabColor(NSInteger index);
void EditorCopyText(NSString *text);
NSMenuItem *EditorFindMenuCommandByID(NSMenu *menu, NSString *identifier);

@interface EditorContextView : EditorTextView
@property(nonatomic, weak) EditorDocument *document;
@end
